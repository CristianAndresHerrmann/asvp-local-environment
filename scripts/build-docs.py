"""Render the tracked Markdown and validate the generated site's local links."""

import argparse
from html import escape
from html.parser import HTMLParser
import json
from pathlib import Path, PurePosixPath
import posixpath
import re
import shutil
from string import Template
import subprocess
import sys
from urllib.parse import quote, unquote, urlsplit, urlunsplit


ROOT = Path(__file__).resolve().parents[1]
PUBLISHING = ROOT / "docs/publishing"
ARCHIVE = ROOT / "docs/reference/site"
GITHUB = "https://github.com/CristianAndresHerrmann/asvp-local-environment"
PANDOC_FORMAT = "gfm+raw_html"


class HtmlPage(HTMLParser):
    def __init__(self, html):
        super().__init__()
        self.ids = set()
        self.references = []
        self.feed(html)

    def handle_starttag(self, tag, attrs):
        attributes = dict(attrs)
        if attributes.get("id"):
            self.ids.add(attributes["id"])
        for key in ("href", "src"):
            if attributes.get(key):
                self.references.append(attributes[key])


def pandoc(content, input_format, output_format):
    result = subprocess.run(
        ["pandoc", "-f", input_format, "-t", output_format, "--wrap=none"],
        input=content,
        encoding="utf-8",
        capture_output=True,
        check=True,
    )
    return result.stdout


def local_target(source, link):
    return posixpath.normpath(posixpath.join(posixpath.dirname(source), unquote(link)))


def rewrite_links(node, source, routes, revision, output, errors):
    if isinstance(node, list):
        for child in node:
            rewrite_links(child, source, routes, revision, output, errors)
        return
    if not isinstance(node, dict):
        return

    if node.get("t") in {"Link", "Image"}:
        destination = node["c"][2]
        url = urlsplit(destination[0])
        if not url.scheme and not url.netloc and url.path and not url.path.startswith("/"):
            path = local_target(source, url.path)
            if path == "docs/reference/site/index.html":
                destination[0] = GITHUB + "/tree/" + revision + "/docs/reference/site"
            elif path in routes:
                destination[0] = urlunsplit(("", "", routes[path], url.query, url.fragment))
            elif path == "docs/architecture/arquitectura.svg":
                destination[0] = "arquitectura.svg"
            elif path.startswith("experiments/reservas/") and (output / ("anexo-" + PurePosixPath(path).name + ".html")).is_file():
                destination[0] = "anexo-" + PurePosixPath(path).name + ".html"
            elif (ROOT / path).resolve().is_relative_to(ROOT) and (ROOT / path).exists():
                kind = "tree" if (ROOT / path).is_dir() else "blob"
                destination[0] = urlunsplit(("https", "github.com", f"/CristianAndresHerrmann/asvp-local-environment/{kind}/{revision}/{quote(path)}", url.query, url.fragment))
            else:
                errors.append(f"{source}: destino inexistente {destination[0]}")
    rewrite_links(node.get("c"), source, routes, revision, output, errors)


def document_title(document):
    for block in document["blocks"]:
        if block.get("t") == "Header" and block["c"][0] == 1:
            heading = dict(document, blocks=[{"t": "Plain", "c": block["c"][2]}])
            return pandoc(json.dumps(heading), "json", "plain").strip()
    raise ValueError("Cada documento publicado necesita un encabezado de nivel 1.")


def navigation(groups, titles, current):
    links = []
    for group, pages in groups.items():
        links.append(f'<div class="group">{escape(group)}</div>')
        for page in pages:
            active = ' on" aria-current="page' if page == current else ""
            links.append(f'<a class="navdoc{active}" href="{page}">{escape(titles[page])}</a>')
    links.append('<a class="navtop" href="anexos.html">Archivos del piloto</a>')
    return "\n".join(links)


def check_site(output):
    pages = {path.name: HtmlPage(path.read_text(encoding="utf-8")) for path in output.glob("*.html")}
    errors = []
    for name, page in pages.items():
        for target in page.references:
            url = urlsplit(target)
            if url.scheme or url.netloc:
                continue
            path = unquote(url.path).removeprefix("/") or name
            fragment = unquote(url.fragment)
            if not (output / path).exists():
                errors.append(f"{name}: destino inexistente {target}")
            elif fragment and path in pages and fragment not in pages[path].ids:
                errors.append(f"{name}: ancla inexistente {target}")
    return errors


def build(output, revision, dirty=False):
    groups = json.loads((PUBLISHING / "pages.json").read_text(encoding="utf-8"))
    pages = {page: source for group in groups.values() for page, source in group.items()}
    routes = {source: page for page, source in pages.items()}
    documents = {
        page: json.loads(pandoc((ROOT / source).read_text(encoding="utf-8"), PANDOC_FORMAT, "json"))
        for page, source in pages.items()
    }
    titles = {page: document_title(document) for page, document in documents.items()}
    template = Template((PUBLISHING / "page.html").read_text(encoding="utf-8"))

    if dirty:
        environment_label = "Vista local (sin confirmar)"
        if revision == "0" * 40:
            source_meta = "Versión local modificada (sin historial Git)"
        else:
            commit_url = f"{GITHUB}/commit/{revision}"
            source_meta = (
                f'Versión local modificada · base <a href="{commit_url}">'
                f"<code>{revision[:12]}</code></a> (cambios sin confirmar)"
            )
    else:
        environment_label = "Acceso privado"
        commit_url = f"{GITHUB}/commit/{revision}"
        source_meta = f'Fuente <a href="{commit_url}"><code>{revision[:12]}</code></a>'

    shutil.copytree(ARCHIVE, output, dirs_exist_ok=True)
    errors = []
    for page, document in documents.items():
        rewrite_links(document["blocks"], pages[page], routes, revision, output, errors)
        article = pandoc(json.dumps(document), "json", "html5")
        breadcrumb = '<div class="crumb"><a href="index.html">Documentación</a></div>' if page != "index.html" else ""
        html = template.substitute(
            title=escape(titles[page]),
            navigation=navigation(groups, titles, page),
            breadcrumb=breadcrumb,
            article=article,
            environment_label=environment_label,
            source_meta=source_meta,
        )
        (output / page).write_text(html, encoding="utf-8")

    # Existing annex URLs are also part of the published site's navigation.
    for path in output.glob("anexo*.html"):
        html = path.read_text(encoding="utf-8")
        sidebar = f'<aside id="side"><div class="side-title">ASVP</div><nav aria-label="Documentos">{navigation(groups, titles, path.name)}</nav></aside>'
        html = re.sub(r'<aside id="side">.*?</aside>', lambda _: sidebar, html, count=1, flags=re.DOTALL)
        path.write_text(html, encoding="utf-8")

    errors.extend(check_site(output))
    if errors:
        raise ValueError("\n".join(dict.fromkeys(errors)))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True, help="Directorio de salida nuevo o vacío.")
    parser.add_argument("--revision", required=True, help="SHA completo del checkout de documentación.")
    parser.add_argument(
        "--dirty",
        action="store_true",
        help="Indica que el working tree contiene modificaciones locales sin confirmar.",
    )
    args = parser.parse_args()
    if not re.fullmatch(r"[0-9a-f]{40}", args.revision):
        parser.error("--revision debe ser un SHA Git completo")
    output = args.output.resolve()
    if output.exists() and (not output.is_dir() or any(output.iterdir())):
        parser.error("--output debe ser un directorio nuevo o vacío")
    if output == ARCHIVE or ARCHIVE in output.parents or output in ARCHIVE.parents:
        parser.error("--output debe estar separado de la copia histórica")
    try:
        build(output, args.revision, dirty=args.dirty)
    except subprocess.CalledProcessError as error:
        sys.exit(error.stderr or str(error))
    except (OSError, ValueError) as error:
        sys.exit(str(error))
    print(f"Documentación generada y enlaces locales validados en {output}")


if __name__ == "__main__":
    main()
