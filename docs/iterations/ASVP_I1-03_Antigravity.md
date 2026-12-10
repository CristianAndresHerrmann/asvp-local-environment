# ASVP · I1-03 · Inicializar y verificar el entorno local

Trabajá en la carpeta actual de Autonomous Software Verification Platform. El host es Windows y el repositorio Git raíz ya está inicializado. Inspeccioná el estado, los remotos, las instrucciones y la documentación existentes. Presentá un plan breve y ejecutalo. El objetivo es dejar el entorno reproducible, la CI preparada para el primer push y evidencia de lo que realmente funciona. El proyecto es individual y se desarrolla con costo monetario tendiente a cero.

## Decisiones y alcance

Aplicá D-05, acordada el 8/12/2026. ASVP es un monolito modular Laravel. React con TypeScript e Inertia comparte las rutas, la sesión y el origen de Laravel. Eloquent persiste en PostgreSQL desde I1. La cola de Laravel también usa PostgreSQL. La web y el worker son procesos distintos de la misma aplicación e imagen. El fixture confiable es un servicio local separado. Usá Laravel Filesystem para evidencias persistentes. Sail es la base de desarrollo en Docker Compose. Si publicás o adaptás sus Dockerfiles para fijar runtimes y eliminar servicios sobrantes, explicá el ajuste.

I1-01 e I1-02 están validadas en diseño. I1-03 incluye una corrida técnica mínima con criterio, commit y evidencia recuperable. Reservá para I1-04 el flujo de producto del cupón, los veredictos por obligación, la importación de evidencias y la regresión de reservas. I1-05 es la revisión de la demo. Mantené fuera del bootstrap la autenticación funcional, servicios de IA, ejecución de repositorios externos, Redis, colas externas y despliegue público. Nunca montes el socket Docker en la aplicación ni en el worker o fixture.

Referencias del proyecto:
- https://asvp-cuaderno-discovery-7c21.cherrmann.chatgpt.site/decisions.html
- https://asvp-cuaderno-discovery-7c21.cherrmann.chatgpt.site/roadmap.html
- https://asvp-cuaderno-discovery-7c21.cherrmann.chatgpt.site/i1-02-flujo-de-verificacion.html

## Versiones de partida al 9/12/2026

| Componente | Selección |
|---|---|
| laravel/framework, PHP, Composer | 13.46.0, 8.5.13, 2.11.4 |
| Laravel Sail, PostgreSQL | 1.72.0, 18.7 |
| Node.js LTS, npm | 24.24.0, 11.21.3 |
| react y react-dom | 19.3.1 en ambos |
| inertiajs/inertia-laravel y @inertiajs/react | 3.8.0 y 3.11.0 respectivamente |
| TypeScript y Vite | 6.0.3 y 8.4.2 |
| laravel-vite-plugin y @vitejs/plugin-react | 3.2.1 y 6.3.1 |
| Tailwind CSS y @tailwindcss/vite | 4.3.5, con el plugin en la versión correspondiente |
| shadcn/ui | Sólo componentes utilizados. Si usás su CLI, fijá su versión exacta y revisá el código incorporado. |
| Compose y base Linux | Plugin docker compose. Referencia 5.8.1. En Windows comprobá el plugin incluido con Docker Desktop antes de proponer cambios. Preferir Debian 13 Trixie donde la imagen oficial o la base de Sail lo permita. |
| Testing y calidad PHP | Pest 4.7.8, plugin Laravel 4.1.0, PHPUnit 12.x sujeto a las restricciones reales de Pest, Pint 1.32.3, PHPStan 2.4.0, Larastan 3.16.0 y Xdebug 3.x compatible con PHP 8.5 para cobertura |
| Testing y calidad JS | Vitest compatible con Vite 8, React Testing Library, user-event cuando aplique, jsdom, ESLint con typescript-eslint y React Hooks, Prettier 3.x. Playwright Test 1.65.2 con sus navegadores correspondientes. |
| Auditorías y automatización | Composer Audit, npm audit, Gitleaks, Trivy, actionlint y Dependabot o equivalente del proveedor |

Estos son candidatos para el bootstrap. Verificá soporte, metadata de Composer/npm, peer dependencies, fechas, advisories y disponibilidad de los artefactos oficiales antes de instalarlos. Confirmá también las versiones efectivas dentro de las imágenes construidas. Para entradas sin parche especificado resolvé una versión estable compatible, registrala y bloqueala. Fijá paquetes con composer.lock y package-lock.json, imágenes por tag concreto y digest, herramientas de CI por versión verificable y acciones por SHA completo. Si un parche posterior corrige un advisory, usalo dentro de la rama elegida y registrá la diferencia. Si una rama impide una solución soportada, explicá el conflicto y la alternativa antes de cambiar la major. Evitá latest, prereleases, --force, --legacy-peer-deps y --ignore-platform-reqs. Instalá desde los locks en las ejecuciones siguientes. Documentá en docs/architecture/TECHNOLOGY_VERSIONS.md versión prevista, efectiva, URL de origen, digest o lock, fecha y auditoría.

## Repositorios e integración

1. Conservá la raíz, su nombre, historia, remotos y cambios locales. Inicializá backend/ y frontend/ como repositorios Git locales independientes cuando falten. En la raíz usá ignores anclados /backend/ y /frontend/ y verificá que el índice no contenga archivos hijos ni gitlinks accidentales. El responsable eligió esta organización después de la propuesta D-03 de una raíz temporal. Documentá esa precisión sin alterar decisiones históricas.
2. La raíz mantiene Compose, infraestructura, scripts, documentación, fixture técnico, pruebas transversales, CI de integración y un manifiesto de componentes. El backend mantiene Laravel, migraciones, jobs, pruebas PHP y su workflow. El frontend mantiene páginas y componentes, assets, package-lock, Vite, pruebas JS y su workflow. Cada repositorio tiene README y .env.example donde corresponda. Respetá archivos existentes.
3. Componé una sola aplicación. Laravel sirve el documento y los endpoints Inertia. Vite consume las fuentes del repo frontend. Definí explícitamente dónde Blade y Laravel encuentran el hot file, el manifiesto y los assets compilados. Probá HMR desde el navegador de Windows y un build sin el servidor de Vite, incluido un recorrido entre dos páginas mínimas y una prop proveniente de Laravel. El frontend debe compilar sin un servidor Laravel activo. Evitá duplicar fuentes, crear una API REST alternativa o exigir symlinks manuales en Windows.
4. En el host sólo se requieren Git, Docker con Compose, terminal y navegador. Bootstrap, Composer, Artisan, Node/npm, migraciones, tests, linters, scanners y navegadores automatizados corren en contenedores. Ofrecé comandos o scripts PowerShell para levantar, parar, reconstruir, consultar logs y ejecutar la misma validación que CI. Usá contenedores temporales para romper la dependencia inicial de vendor/ o node_modules/.

## Servicios y prueba de aceptación de I1-03

1. Levantá web Laravel, worker Laravel con queue:work y conexión database, PostgreSQL y fixture HTTP confiable. Sumá Vite para desarrollo y runners de prueba cuando correspondan. Separá la base de test de la de desarrollo. Usá PDO PostgreSQL, migraciones para la app y la cola, credenciales de mínimo privilegio y health checks. Configurá volúmenes nombrados en el directorio de datos efectivo de PostgreSQL 18 y en el disco de evidencia, compartido por web y worker. Publicá al host sólo los puertos necesarios, ligados a loopback. Excluí secretos, .env reales y datos persistentes de Git y de los artefactos.
2. Implementá un smoke técnico con un fixture y datos de versión conocida. Fijá antes de encolar un criterio técnico, el identificador del repo y el SHA real del fixture probado. Usá una respuesta observable y una expectativa explícita. La web o un comando de prueba crea una corrida con ID único y la encola después del commit de base. El worker consulta el fixture, guarda la observación en el disco de evidencias y vincula corrida, criterio, revisión y referencia al archivo en PostgreSQL. Comprobá la expectativa mediante una assertion determinística. Usá espera acotada con diagnóstico si el worker no consume. Una respuesta HTTP 200 de la web o un job completado, por sí solos, no acreditan el resultado. Si sólo existe un repo sin primer commit, usá un fixture con commit real en un repositorio temporal de prueba y declaralo en el informe. Nunca atribuyas archivos modificados a un HEAD que no los contiene.
3. Antes de recrear los servicios, anotá ID, SHA, criterio y hash del artefacto. Recreá los contenedores sin eliminar volúmenes. Recuperá la misma corrida por ID y verificá que persistan la referencia y los mismos bytes, sin volver a ejecutar ni regenerar el archivo. Verificá también build, migraciones y bootstrap desde un checkout limpio o un entorno temporal equivalente. Reportá aparte lo ejecutado sobre la PC del responsable y lo ejecutado en CI.
4. Aislá los recursos de cada prueba. Conservá el trabajo y los volúmenes del usuario. Reservá limpiezas destructivas para recursos temporales que el propio test creó y verificó como suyos.

## Calidad y CI desde el primer push

- Backend: validar composer.json/lock y requisitos de plataforma, ejecutar Pint, PHPStan/Larastan y Pest (unitarias, HTTP/Inertia e integración real con PostgreSQL), generar cobertura con Xdebug y reportes, ejecutar Composer Audit con dependencias de desarrollo, Gitleaks y actionlint.
- Frontend: npm ci, TypeScript estricto, ESLint, Prettier, Vitest con React Testing Library para props e interacción observable, cobertura, build, npm audit incluyendo dependencias de desarrollo, Gitleaks y actionlint.
- Raíz: validar el manifiesto y Compose, ensamblar revisiones exactas, construir, migrar, levantar y ejecutar el smoke de cola, persistencia y evidencia. Con Playwright probar la integración HTTP/Inertia/React con assets compilados. Retener reportes, logs saneados y trazas o screenshots relevantes en caso de fallo. Ejecutar Trivy sobre imágenes y configuración, Gitleaks y actionlint. Aplicar los controles de imagen a cada repo que sea dueño de una imagen.
- GitHub Actions si coincide con el proveedor de los remotos. Si faltan remotos, preparar sus workflows bajo ese supuesto. Un workflow por repo ante push y pull_request; el de raíz coordina la integración. En el manifiesto registrar URL y SHA completos reales. Para probar un cambio de un componente, combinar su SHA candidato con el SHA fijado del otro. Una PR de actualización del manifiesto en la raíz es suficiente para disparar esa combinación. Validá que no se resuelvan ramas flotantes. Si faltan remotos o primeros commits, probá el procedimiento con repositorios locales temporales y dejá la validación remota pendiente, sin inventar URLs o SHAs.
- Usá permissions mínimos, timeouts, cancelación de ejecuciones obsoletas, limpieza de recursos temporales y retención acotada de artefactos. Determiná el permiso mínimo de lectura necesario para repos privados. Configurá actualizaciones revisables para Composer, npm, imágenes y Actions. Documentá primer push, checks requeridos, protecciones de rama disponibles y cuotas. Sin entorno de despliegue definido, la entrega verificable son artefactos de CI. No publiques imágenes ni despliegues.
- Fallar si fallan tests, build, migraciones, tipos, formato, scanners obligatorios o integridad de evidencia. Secretos reales y vulnerabilidades altas/críticas son bloqueantes. Registrar y evaluar medias y bajas con identificador, versión, corrección y fecha. Corregir lo viable y solicitar autorización para cualquier excepción. Una fuente de advisories inaccesible bloquea ese control. No ocultar errores ni afirmar «cero vulnerabilidades» por la fecha de publicación de un paquete.

## Entrega

Dejá README por repo, guía PowerShell de bootstrap desde cero, procedimiento básico de backup/restauración, matriz de versiones, manifiesto de revisiones, política de CI y un informe corto de I1-03. Para cada comprobación indicá comando, revisión, esperado, observado, código de salida, evidencia y estado: aprobada, fallida, bloqueada, inconclusa o no ejecutada. Distinguí validación local de ejecución real en el proveedor y estado técnico del job de cumplimiento del criterio. Explicá cómo recuperar una evidencia por ID después de recrear el entorno.

Preservá los archivos y decisiones existentes. No crees repos remotos, commits en los repos del responsable, pushes, despliegues ni cambios externos sin autorización. Podés crear historial sintético exclusivamente en directorios temporales para verificar el bootstrap. Si falta acceso, completá todo lo verificable y registrá el bloqueo exacto. Actualizá PROJECT_STATUS.md con resultados reales. I1-04 e I1-05 quedan pendientes.
