package modelo;

/* ===========================================================================
   Seguridad.java — Utilidades de seguridad (hash de contraseñas)
   JAMMA Airlines — Proyecto Final Programación de Software II
   ---------------------------------------------------------------------------
   La tabla USUARIO_SISTEMA guarda la columna password_hash VARCHAR2(64).
   Nunca se guarda la contraseña en texto plano: se guarda su hash SHA-256
   en hexadecimal (64 caracteres). Al iniciar sesión se hashea lo que el
   usuario escribió y se compara contra lo guardado.
   =========================================================================== */

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

public class Seguridad {

    /**
     * Calcula el hash SHA-256 de un texto y lo devuelve en hexadecimal
     * en MAYÚSCULAS (64 caracteres), compatible con la columna
     * usuario_sistema.password_hash y con RAWTOHEX/STANDARD_HASH de Oracle.
     *
     * @param texto contraseña en texto plano escrita por el usuario
     * @return hash SHA-256 en hexadecimal mayúsculas, o cadena vacía si falla
     */
    public static String sha256(String texto) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] bytes = md.digest(texto.getBytes(StandardCharsets.UTF_8));

            /* Convertir los 32 bytes a 64 caracteres hexadecimales */
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) {
                sb.append(String.format("%02X", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            /* SHA-256 siempre existe en Java; esto no debería ocurrir */
            return "";
        }
    }
}
