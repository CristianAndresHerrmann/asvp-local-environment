"""Observa únicamente el criterio y la interfaz HTTP pública del fixture."""
import json
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

def evaluate(base, criterion):
    exchanges, checks = [], []
    def result(status, reason):
        return dict(veredicto=status, motivo=reason, intercambios=exchanges, checks=checks)
    def request(path, payload=None):
        data = None if payload is None else json.dumps(payload).encode()
        req = Request(base + path, data=data, headers={"Content-Type": "application/json"})
        try:
            response = urlopen(req, timeout=3)
        except HTTPError as err:
            response = err
        with response:
            body = json.load(response)
            exchanges.append(dict(metodo=req.get_method(), ruta=path, entrada=payload,
                                  http=response.status, salida=body))
            return body
    def compare(label, expected, observed):
        equal = None if observed is None else observed == expected
        checks.append(dict(obligacion=label, esperado=expected, observado=observed, coincide=equal))

    if criterion == "ambiguo":
        return result("inconcluso", "El ticket carece de umbral autorizado")
    if criterion == "sin_prueba":
        return result("no cubierto", "Falta caso diseñado para el criterio")
    if criterion not in ("tres", "cuatro"):
        raise ValueError(criterion)
    try:
        before = request("/disponibilidad").get("plazas")
        if before != 10:
            return result("bloqueado", "Precondición de diez plazas sin confirmar")
        boundary = criterion == "tres"
        observed = request("/reservas", {"plazas": 3 if boundary else 4})
        compare("resultado de negocio", "aceptada" if boundary else "rechazada",
                observed.get("resultado"))
        if not boundary:
            compare("conservación", before, request("/disponibilidad").get("plazas"))
    except (URLError, TimeoutError, ValueError) as exc:
        if any(c["coincide"] is False for c in checks):
            return result("fallido", "Contradicción observada antes de perder evidencia")
        return result("inconcluso", "Observación interrumpida: " + type(exc).__name__)
    if any(c["coincide"] is False for c in checks):
        return result("fallido", "Contradicción con una obligación")
    if any(c["coincide"] is None for c in checks):
        return result("inconcluso", "Falta observación para una obligación")
    return result("aprobado", "Se verificaron las obligaciones del escenario")
