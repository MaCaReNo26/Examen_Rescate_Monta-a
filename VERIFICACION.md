# Verificación de Escenarios - Rescate en Montaña

| Funcionalidad | Escenario | Cómo lo probé | Resultado | Evidencia |
| :--- | :--- | :--- | :--- | :--- |
| **Control de Acceso** | Entrar al rol | Presioné los botones con emojis "Entrar como andinista" y "Entrar como rescatista" en la pantalla inicial. | Sí cumple | `evidencias/01_roles.png` `evidencias/andinista.png` `evidencias/rescatista.png`|
| **Control de Acceso** | Salir del rol (Seguridad 30s) | Como andinista presioné "Salir", verifiqué el mensaje de advertencia y esperé 30 segundos para confirmar la salida y detener el envío GPS. | Sí cumple | `evidencias/02_salir_30s.png` |
| **Sensores** | Sensor simulado | Probé "Simular Caída" viendo "SIMULADA". | Sí cumple | `evidencias/03_sensor.png` |
| **Detección de Caídas** | Posible caída (20s) | Activé una caída y verifiqué la cuenta regresiva de 20 segundos junto con el botón verde "ESTOY BIEN". | Sí cumple | `evidencias/04_cuenta_20s.png` |
| **Detección de Caídas** | El andinista está bien | Presioné "ESTOY BIEN" antes de llegar a 0; se canceló la alerta y apareció el mensaje del sistema en el chat. | Sí cumple | `evidencias/05_estoy_bien.png` |
| **Detección de Caídas** | Sin respuesta (Alerta) | Dejé que la cuenta regresiva de 20 segundos llegara a 0; se guardó la posición, sonó la alarma en el rescatista y llegó la alerta al chat. | Sí cumple | `evidencias/06_alerta_sonora.png` |
| **Geolocalización** | Seguimiento cada 15s | Concedí permiso GPS al andinista y comprobé en el mapa del rescatista que el marcador se actualiza automáticamente cada 15 segundos. | Sí cumple | `evidencias/07_mapa_realtime.png` |
| **Geolocalización** | Permiso negado | Rechacé el permiso de ubicación en el andinista; la app mostró la explicación sin cerrarse y permitió reintentar. | Sí cumple | `evidencias/08_permiso_negado.png` |
| **Clima Externo** | Consulta del clima | Abrí la pantalla del rescatista con la ubicación activa y presioné actualizar para ver temperatura y viento desde Open-Meteo. | Sí cumple | `evidencias/09_clima_ok.png` |
| **Clima Externo** | Fallo de API de clima | Desconecté internet en el rescatista y actualicé el clima; mostró "No se pudo obtener el clima en esa ubicación" y el botón Reintentar. | Sí cumple | `evidencias/10_clima_error.png` |
| **Chat Realtime** | Mensajes en tiempo real | Envié mensajes desde el dispositivo del andinista y aparecieron instantáneamente en el del rescatista sin recargar. | Sí cumple | `evidencias/11_chat_realtime.png` |
| **Chat Realtime** | Historial y mensajes del sistema | Verifiqué el orden cronológico, la fecha tipo WhatsApp, la hora y la distinción visual entre andinista, rescatista y sistema. | Sí cumple | `evidencias/12_chat_historial.png` |