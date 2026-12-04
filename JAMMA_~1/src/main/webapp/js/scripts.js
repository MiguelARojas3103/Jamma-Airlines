/* ===================================================
   JAMMA AIRLINES — JavaScript auxiliar
   Funciones de apoyo visual del sitio (tabs, filtros,
   confirmaciones y validación de contraseñas).

   IMPORTANTE (versión JSP):
   - Se ELIMINÓ la función validarLogin() que simulaba
     el inicio de sesión con credenciales escritas en el
     navegador (inseguro y sin base de datos).
     El login real ahora lo procesa el SERVIDOR en
     validar-login.jsp contra la tabla USUARIO_SISTEMA
     de Oracle, comparando el hash SHA-256 de la clave.
   - Los formularios ya NO llaman funciones JS para
     "guardar" datos: envían POST al propio JSP, que
     ejecuta INSERT/UPDATE o procedimientos PL/SQL.
   =================================================== */

/* --- Función para cambiar pestañas (tabs) --- */
function cambiarTab(idContenido, botonActivo) {
    /* Ocultar todos los contenidos de tab */
    var contenidos = document.querySelectorAll('.tab-contenido');
    contenidos.forEach(function(c) {
        c.classList.remove('activo');
    });

    /* Desactivar todos los botones de tab */
    var tabs = document.querySelectorAll('.tab');
    tabs.forEach(function(t) {
        t.classList.remove('activo');
    });

    /* Mostrar el seleccionado */
    document.getElementById(idContenido).classList.add('activo');
    botonActivo.classList.add('activo');
}

/* --- Confirmar antes de eliminar/cancelar --- */
function confirmarEliminar(mensaje) {
    return confirm(mensaje || '¿Estás seguro de que deseas eliminar este registro?');
}

/* --- Mostrar/ocultar un elemento por ID --- */
function toggleVisibilidad(id) {
    var el = document.getElementById(id);
    if (el) {
        el.style.display = (el.style.display === 'none' || el.style.display === '') ? 'block' : 'none';
    }
}

/* --- Filtro simple de tabla por texto (solo visual, en el navegador) --- */
function filtrarTabla(inputId, tablaId) {
    var texto = document.getElementById(inputId).value.toLowerCase();
    var filas  = document.querySelectorAll('#' + tablaId + ' tbody tr');
    filas.forEach(function(fila) {
        var contenido = fila.textContent.toLowerCase();
        fila.style.display = contenido.includes(texto) ? '' : 'none';
    });
}

/* --- Validación de contraseñas del formulario de registro ---
   Comprueba EN EL NAVEGADOR que ambas contraseñas coincidan y
   tengan al menos 8 caracteres antes de enviar el formulario.
   OJO: esta validación es solo de comodidad para el usuario;
   registro-usuario.jsp repite la misma validación en el SERVIDOR,
   porque el JavaScript del cliente siempre se puede desactivar. */
function validarPasswords(idPass1, idPass2) {
    var p1 = document.getElementById(idPass1).value;
    var p2 = document.getElementById(idPass2).value;

    if (p1.length < 8) {
        alert('La contraseña debe tener al menos 8 caracteres.');
        return false; /* cancela el envío del formulario */
    }
    if (p1 !== p2) {
        alert('Las contraseñas no coinciden.');
        return false;
    }
    return true; /* permite el POST al servidor */
}

/* --- Validacion de contrasenas coincidentes (registro-usuario.jsp) --- */
function validarPasswords(id1, id2) {
    var p1 = document.getElementById(id1).value;
    var p2 = document.getElementById(id2).value;
    if (p1 !== p2) {
        alert('Las contrasenas no coinciden.');
        return false;
    }
    return true;
}
