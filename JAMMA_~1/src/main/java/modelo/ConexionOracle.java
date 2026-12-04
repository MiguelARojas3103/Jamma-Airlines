package modelo;

/* ===========================================================================
   ConexionOracle.java — Clase de conexión a la base de datos Oracle
   JAMMA Airlines — Proyecto Final Programación de Software II
   Grupo 4: Velásquez, Roca, Barría, Rojas, Gálvez
   Universidad Tecnológica de Panamá — 2025
   ---------------------------------------------------------------------------
   Esta clase centraliza la conexión JDBC. Todas las páginas JSP la usan así:

       Connection cn = ConexionOracle.getConexion();
       ... consultas ...
       cn.close();

   REQUISITO: el driver ojdbc8.jar debe estar en WebContent/WEB-INF/lib/
   (ver GUIA_CONEXION_ORACLE.md en la raíz del proyecto).
   =========================================================================== */

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class ConexionOracle {

    /* ------------------------------------------------------------------
       PARÁMETROS DE CONEXIÓN — EDITAR SEGÚN SU INSTALACIÓN DE ORACLE
       ------------------------------------------------------------------
       Formato de la URL (driver thin):
           jdbc:oracle:thin:@//HOST:PUERTO/SERVICIO   (service name)
           jdbc:oracle:thin:@HOST:PUERTO:SID          (SID, instalaciones viejas)

       Ejemplos frecuentes:
         - Oracle 21c/18c XE local:  jdbc:oracle:thin:@//localhost:1521/XEPDB1
         - Oracle 11g XE local:      jdbc:oracle:thin:@localhost:1521:XE
         - Servidor de la universidad: preguntar host/servicio al profesor.
       ------------------------------------------------------------------ */
	private static final String URL     = "jdbc:oracle:thin:@localhost:1521:XE";
	private static final String USUARIO = "JAMMA";
	private static final String CLAVE   = "jamma123";

    /* Nombre de la clase del driver JDBC de Oracle */
    private static final String DRIVER  = "oracle.jdbc.OracleDriver";

    /**
     * Devuelve una conexión abierta hacia la base de datos Oracle.
     * Quien la usa es responsable de cerrarla (cn.close()) al terminar.
     *
     * @return objeto Connection listo para crear Statements
     * @throws SQLException si el driver no está en WEB-INF/lib o si
     *         los datos de conexión (URL/usuario/clave) son incorrectos
     */
    public static Connection getConexion() throws SQLException {
        try {
            /* 1. Cargar (registrar) el driver de Oracle en memoria */
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            /* El .jar del driver no está en el classpath del servidor */
            throw new SQLException(
                "No se encontró el driver de Oracle (ojdbc8.jar). " +
                "Copie el archivo en WebContent/WEB-INF/lib y reinicie Tomcat.", e);
        }
        /* 2. Abrir la conexión con la URL, usuario y clave configurados */
        return DriverManager.getConnection(URL, USUARIO, CLAVE);
    }

    /**
     * Método de prueba: permite verificar la conexión SIN desplegar la web.
     * En Eclipse: clic derecho sobre este archivo → Run As → Java Application.
     * (Para esta prueba el ojdbc8.jar debe estar también en el Build Path.)
     */
    public static void main(String[] args) {
        System.out.println("Probando conexión a Oracle...");
        try (Connection cn = getConexion()) {
            System.out.println("¡CONEXIÓN EXITOSA! -> " + cn.getMetaData().getURL());
            System.out.println("Usuario conectado : " + cn.getMetaData().getUserName());
        } catch (SQLException e) {
            System.out.println("FALLÓ LA CONEXIÓN: " + e.getMessage());
        }
    }
}
