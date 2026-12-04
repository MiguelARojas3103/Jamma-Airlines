
<div align="center">


  # ✈️ JAMMA Airlines

  ### Airline Management & Reservation System

  Sistema web integral de gestión de operaciones aéreas y reservas de vuelos.

  ![Java](https://img.shields.io/badge/Java-21-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
  ![JSP](https://img.shields.io/badge/JSP-1E2D6B?style=for-the-badge)
  ![Oracle](https://img.shields.io/badge/Oracle-F80000?style=for-the-badge&logo=oracle&logoColor=white)
  ![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
  ![CSS3](https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css3&logoColor=white)
  ![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)
  ![Tomcat](https://img.shields.io/badge/Tomcat-9-F8DC75?style=for-the-badge&logo=apachetomcat&logoColor=black)

  ![Status](https://img.shields.io/badge/Status-Academic_Project-1ABCB8?style=flat-square)
  ![Year](https://img.shields.io/badge/Year-2025-blue?style=flat-square)

</div>

---

## 📖 Sobre el proyecto

**JAMMA Airlines** es una aplicación web desarrollada para centralizar y digitalizar los principales procesos administrativos y operativos de una aerolínea.

La plataforma permite gestionar pasajeros, usuarios, reservas, aeronaves, rutas, horarios y vuelos mediante un sistema de acceso basado en roles, utilizando Oracle Database como motor de almacenamiento y JDBC para la comunicación entre la aplicación y la base de datos.

El proyecto fue desarrollado como parte de la asignatura **Programación de Software II** de la carrera de Ingeniería de Software en la Universidad Tecnológica de Panamá (UTP).

## 🎯 Objetivos

- Digitalizar los procesos de gestión y reserva de vuelos.
- Centralizar la información de pasajeros y operaciones aéreas.
- Implementar un sistema de autenticación basado en roles.
- Integrar tecnologías de desarrollo web con bases de datos relacionales.
- Facilitar la administración y consulta de información mediante reportes.

## 🚀 Funcionalidades principales

### 🔐 Autenticación y usuarios

- Inicio y cierre de sesión.
- Registro de usuarios.
- Control de acceso basado en roles.
- Hash de contraseñas mediante SHA-256.
- Gestión de sesiones.

### 👥 Gestión de pasajeros

- Registro y consulta de pasajeros.
- Edición de información personal.
- Eliminación de registros.
- Consulta del historial de pasajeros.

### 🎫 Gestión de reservas

- Consulta de vuelos disponibles.
- Creación de reservas.
- Selección de clase de vuelo.
- Asignación y modificación de asientos.
- Cancelación de reservas.
- Realización de check-in.

### 🛫 Operaciones aéreas

- Gestión de rutas aéreas.
- Administración de aeronaves.
- Registro y consulta de horarios.
- Gestión de vuelos.
- Consulta de información operativa.

### 📊 Reportes administrativos

- Indicadores de vuelos.
- Reservas confirmadas.
- Reportes de ingresos.
- Ocupación de vuelos.
- Distribución de reservas por clase.

## 🛠️ Tecnologías utilizadas

| Tecnología | Aplicación |
|---|---|
| Java 21 | Programación y lógica de negocio |
| JSP | Generación dinámica de páginas web |
| HTML5 | Estructura de interfaces |
| CSS3 | Diseño y estilos visuales |
| JavaScript | Interactividad del frontend |
| Oracle Database | Gestión y almacenamiento de datos |
| SQL | Consultas y operaciones sobre datos |
| JDBC | Conexión entre Java y Oracle |
| Apache Tomcat 9 | Servidor de aplicaciones web |
| Eclipse IDE | Entorno de desarrollo |

## 🏗️ Arquitectura del sistema

La aplicación integra tecnologías frontend, backend y persistencia de datos mediante una organización conceptual por capas.

```mermaid
flowchart TD
    A[Usuario] --> B[Interfaz Web]
    B --> C[HTML, CSS y JavaScript]
    C --> D[JSP - Apache Tomcat]
    D --> E[Java - Logica y Seguridad]
    E --> F[JDBC]
    F --> G[(Oracle Database)]
    G --> H[Tablas y Vistas]
    G --> I[Procedimientos Almacenados]
    G --> J[Secuencias]
```

La implementación actual utiliza páginas JSP con lógica de aplicación y consultas SQL integradas, apoyadas por clases Java para la conexión y seguridad.

## 👤 Roles del sistema

| Rol | Responsabilidades |
|---|---|
| `CLIENTE` | Consultar vuelos y gestionar sus reservas. |
| `AGENTE` | Gestionar pasajeros, reservas y atención al cliente. |
| `ADMIN_OPERACIONES` | Administrar rutas, aeronaves, horarios y vuelos. |
| `ADMIN_GENERAL` | Acceder a los módulos administrativos y reportes del sistema. |

## 📂 Estructura del proyecto

```text
jamma_airlines/
│
├── .settings/
├── .classpath
├── .project
├── README.md
│
└── src/
    └── main/
        ├── java/
        │   └── modelo/
        │       ├── ConexionOracle.java
        │       └── Seguridad.java
        │
        └── webapp/
            ├── css/
            │   └── estilos.css
            │
            ├── js/
            │   └── scripts.js
            │
            ├── img/
            │   └── logo.png
            │
            ├── WEB-INF/
            │   ├── lib/
            │   └── web.xml
            │
            ├── index.jsp
            ├── login.jsp
            ├── validar-login.jsp
            ├── logout.jsp
            ├── registro-usuario.jsp
            ├── editar-pasajero.jsp
            ├── eliminar-pasajero.jsp
            ├── historial-pasajeros.jsp
            ├── reservas.jsp
            ├── rutas-aviones.jsp
            ├── reportes.jsp
            └── sobre-nosotros.jsp
```

## 🗄️ Base de datos

El sistema utiliza **Oracle Database** como motor de base de datos relacional, permitiendo gestionar la información necesaria para las operaciones de la aerolínea.

### Principales entidades

- Pasajeros.
- Usuarios del sistema.
- Reservas.
- Vuelos.
- Rutas.
- Aeronaves.
- Horarios.
- Aeropuertos.

### Vistas

| Vista | Descripción |
|---|---|
| `v_vuelos_disponibles` | Consulta de vuelos disponibles. |
| `v_historial_pasajero` | Historial de operaciones de pasajeros. |
| `v_ocupacion_vuelos` | Información sobre ocupación de vuelos. |

### Procedimientos almacenados

| Procedimiento | Funcionalidad |
|---|---|
| `p_crear_reserva` | Creación de reservas de vuelos. |
| `p_realizar_checkin` | Procesamiento del check-in. |
| `p_cancelar_reserva` | Cancelación de reservas existentes. |

## ⚙️ Instalación y ejecución

### Requisitos previos

Antes de ejecutar el proyecto, es necesario contar con:

- Java Development Kit (JDK 21).
- Eclipse IDE.
- Apache Tomcat 9.
- Oracle Database.
- Controlador JDBC de Oracle (`ojdbc11.jar`).
- Esquema de base de datos correspondiente al proyecto.

### 1. Clonar el repositorio

```bash
git clone https://github.com/TU-USUARIO/jamma-airlines.git
```

### 2. Importar el proyecto

Desde Eclipse IDE:

```text
File
 └── Import
      └── General
           └── Existing Projects into Workspace
```

Seleccionar la carpeta del proyecto e importarla.

### 3. Configurar el servidor

- Agregar Apache Tomcat 9 a Eclipse.
- Configurar el runtime del proyecto.
- Verificar que el entorno utiliza Java 21.

### 4. Configurar la base de datos

Localizar el archivo:

```text
src/main/java/modelo/ConexionOracle.java
```

Configurar los parámetros de conexión correspondientes a la instancia de Oracle Database.

Por motivos de seguridad, se recomienda utilizar variables de entorno para almacenar las credenciales:

```text
DB_URL
DB_USER
DB_PASSWORD
```

### 5. Configurar JDBC

Agregar el controlador JDBC de Oracle en:

```text
src/main/webapp/WEB-INF/lib/
```

### 6. Ejecutar la aplicación

Desde Eclipse:

```text
Run As → Run on Server → Apache Tomcat 9
```

Acceder a la dirección proporcionada por el servidor. Por ejemplo:

```text
http://localhost:8080/jamma_airlines/
```

> **Nota:** Los scripts originales de creación del esquema Oracle no están incluidos en el proyecto. Para ejecutar todas las funcionalidades es necesario disponer de las tablas, vistas, secuencias y procedimientos almacenados correspondientes.

## 🎨 Identidad visual

La identidad visual de JAMMA Airlines está inspirada en la industria de la aviación comercial, utilizando una combinación de colores que transmite profesionalismo, confianza y modernidad.

| Color | Código HEX |
|---|---|
| Azul marino | `#1E2D6B` |
| Turquesa | `#1ABCB8` |
| Azul medio | `#2A5BA8` |
| Blanco frío | `#F5F7FA` |

## 🔒 Seguridad

El proyecto incorpora mecanismos básicos de seguridad:

- Autenticación de usuarios.
- Gestión de sesiones.
- Control de acceso basado en roles.
- Hash de contraseñas.
- Validación de información.

Al tratarse de un proyecto académico, existen oportunidades de mejora en el almacenamiento de contraseñas, la gestión de credenciales y la autorización de operaciones del lado servidor.

## 📈 Roadmap

Posibles mejoras para futuras versiones del sistema:

- [ ] Implementación de una arquitectura MVC completa.
- [ ] Incorporación del patrón DAO.
- [ ] Desarrollo de una API REST.
- [ ] Incorporación de scripts de instalación de la base de datos.
- [ ] Gestión de dependencias mediante Maven.
- [ ] Implementación de BCrypt o Argon2 para contraseñas.
- [ ] Fortalecimiento de la seguridad del backend.
- [ ] Incorporación de pruebas automatizadas.
- [ ] Contenerización mediante Docker.
- [ ] Despliegue en infraestructura cloud.

## 💡 Competencias desarrolladas

Durante el desarrollo de este proyecto se aplicaron conocimientos relacionados con:

- Programación orientada a objetos.
- Desarrollo de aplicaciones web full-stack.
- Diseño y gestión de bases de datos relacionales.
- Integración de sistemas mediante JDBC.
- Autenticación y autorización de usuarios.
- Programación SQL.
- Desarrollo de interfaces web.
- Gestión de requisitos de software.
- Trabajo colaborativo y desarrollo en equipo.

## 👨‍💻 Equipo de desarrollo

| Integrante | Contribución |
|---|---|
| Jonathan Velásquez | Módulo de usuarios |
| María Roca | Frontend, navegación y estilos |
| Ana Barría | Registro y validaciones |
| Miguel Rojas | Módulo de reservas de vuelos |
| Moisés Gálvez | Rutas, aeronaves y reportes |

## 🎓 Contexto académico

| Información | Detalle |
|---|---|
| Universidad | Universidad Tecnológica de Panamá |
| Facultad | Ingeniería de Sistemas Computacionales |
| Carrera | Ingeniería de Software |
| Asignatura | Programación de Software II |
| Grupo | 4 |
| Año | 2025 |
