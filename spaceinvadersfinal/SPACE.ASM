;Proyecto 2 Arquitectura de Computadores 
;Marcelo Aguilar Badilla
;Space Invaders en x86



.MODEL SMALL
.STACK 100h

.DATA
    ; === CONSTANTES DE PANTALLA ===
    ANCHO_PANTALLA     EQU 320
    ALTO_PANTALLA      EQU 200
    
    ; === DATOS DEL JUGADOR ===
    jugador_x          DW 160          ; Posicion X del jugador
    jugador_y          DW 180          ; Posicion Y del jugador
    jugador_ancho      EQU 11          ; Ancho del sprite del jugador
    jugador_alto       EQU 7           ; Alto del sprite del jugador
    jugador_vidas      DB 3            ; Vidas restantes del jugador
    
    ; Sprite de la nave del jugador (
    jugador_sprite     DB 0,0,0,0,0,1,0,0,0,0,0
                       DB 0,0,0,0,1,1,1,0,0,0,0
                       DB 0,0,0,0,1,1,1,0,0,0,0
                       DB 0,1,1,1,1,1,1,1,1,1,0
                       DB 1,1,1,1,1,1,1,1,1,1,1
                       DB 1,1,1,1,1,1,1,1,1,1,1
                       DB 1,1,1,1,1,1,1,1,1,1,1
    
    ; Sprite pequeno para el HUD de vidas 
    icono_vida         DB 0,0,1,0,0
                       DB 0,1,1,1,0
                       DB 1,1,1,1,1
                       DB 1,1,1,1,1
    
    ; === SISTEMA DE PUNTUACION ===
    jugador_puntaje    DW 0            ; Puntuacion acumulada
    ; Puntos por enemigo segun su fila
    puntos_puntaje     DB 30,30,30,30,30,30,30,30,30,30,30    ; Fila 1: 30 pts 
                       DB 30,30,30,30,30,30,30,30,30,30,30    ; Fila 2: 30 pts 
                       DB 20,20,20,20,20,20,20,20,20,20,20    ; Fila 3: 20 pts 
                       DB 20,20,20,20,20,20,20,20,20,20,20    ; Fila 4: 20 pts 
                       DB 10,10,10,10,10,10,10,10,10,10,10    ; Fila 5: 10 pts 
    
    ; Textos del HUD
    texto_puntaje      DB 'SCORE: $'
    texto_victoria     DB 'HAS GANADO!$'
    texto_derrota      DB 'GAME OVER$'
    
    ; === BALA DEL JUGADOR ===
    bala_activa        DB 0            
    bala_x             DW 0            ; Posicion X de la bala
    bala_y             DW 0            ; Posicion Y de la bala
    bala_velocidad     EQU 4           ; Velocidad de la bala
    
    ; === ENEMIGOS ===
    filas_enemigos     EQU 5           ; Numero de filas de enemigos
    columnas_enemigos  EQU 11          ; Numero de columnas de enemigos
    contador_enemigos  DB 55           ; Total de enemigos vivos
    enemigo_vivo       DB 55 DUP(1)   ; Estado de cada enemigo (1=vivo, 0=muerto)
    
    ; Salud de cada enemigo segun su posicion
    enemigo_salud      DB 3,3,3,3,3,3,3,3,3,3,3    ; Filas 1-2: 3 puntos de vida
                       DB 3,3,3,3,3,3,3,3,3,3,3
                       DB 2,2,2,2,2,2,2,2,2,2,2    ; Filas 3-4: 2 puntos de vida
                       DB 2,2,2,2,2,2,2,2,2,2,2
                       DB 1,1,1,1,1,1,1,1,1,1,1    ; Fila 5: 1 punto de vida
    
    ; Posicionamiento de la formacion enemiga
    enemigo_base_x     DW 40           ; Posicion X inicial de la formacion
    enemigo_base_y     DW 30           ; Posicion Y inicial de la formacion
    enemigo_espacio_x  EQU 20          ; Espacio horizontal entre enemigos
    enemigo_espacio_y  EQU 16          ; Espacio vertical entre enemigos
    enemigo_ancho      EQU 11          ; Ancho del sprite del enemigo
    enemigo_alto       EQU 8           ; Alto del sprite del enemigo
    enemigo_direccion  DW 1            ; Direccion de movimiento (1=derecha, -1=izquierda)
    enemigo_offset_x   DW 0            ; Desplazamiento horizontal acumulado
    
    ; Sprite de enemigo tipo 1 (11x8 pixels)
    enemigo_sprite1    DB 0,0,1,0,0,0,0,0,1,0,0
                       DB 0,0,0,1,0,0,0,1,0,0,0
                       DB 0,0,1,1,1,1,1,1,1,0,0
                       DB 0,1,1,0,1,1,1,0,1,1,0
                       DB 1,1,1,1,1,1,1,1,1,1,1
                       DB 1,0,1,1,1,1,1,1,1,0,1
                       DB 1,0,1,0,0,0,0,0,1,0,1
                       DB 0,0,0,1,1,0,1,1,0,0,0
    
    ; Sprite de enemigo tipo 2 (11x8 pixels)
    enemigo_sprite2    DB 0,0,0,1,1,1,1,1,0,0,0
                       DB 0,1,1,1,1,1,1,1,1,1,0
                       DB 1,1,1,1,1,1,1,1,1,1,1
                       DB 1,1,1,0,0,1,0,0,1,1,1
                       DB 1,1,1,1,1,1,1,1,1,1,1
                       DB 0,0,1,1,0,1,0,1,1,0,0
                       DB 0,1,0,0,1,0,1,0,0,1,0
                       DB 1,0,1,0,0,0,0,0,1,0,1
    
    ; Sprite de enemigo tipo 3 (11x8 pixels)
    enemigo_sprite3    DB 0,0,0,0,1,1,1,0,0,0,0
                       DB 0,0,1,1,1,1,1,1,1,0,0
                       DB 0,1,1,1,1,1,1,1,1,1,0
                       DB 1,1,0,1,1,1,1,1,0,1,1
                       DB 1,1,1,1,1,1,1,1,1,1,1
                       DB 0,0,1,0,0,0,0,0,1,0,0
                       DB 0,1,0,1,1,0,1,1,0,1,0
                       DB 1,0,1,0,0,0,0,0,1,0,1
    
    ; Sprite de enemigo danado (2 puntos de vida)
    enemigo_sprite_danado DB 0,0,1,0,0,0,0,0,1,0,0
                          DB 0,0,0,1,0,0,0,1,0,0,0
                          DB 0,0,1,0,1,1,1,0,1,0,0
                          DB 0,1,0,0,1,1,1,0,0,1,0
                          DB 1,1,1,1,1,1,1,1,1,1,1
                          DB 1,0,1,0,1,1,1,0,1,0,1
                          DB 1,0,1,0,0,0,0,0,1,0,1
                          DB 0,0,0,1,1,0,1,1,0,0,0
    
    ; Sprite de enemigo critico (1 punto de vida)
    enemigo_sprite_critico DB 0,0,1,0,0,0,0,0,1,0,0
                           DB 0,0,0,0,0,0,0,1,0,0,0
                           DB 0,0,1,0,1,0,1,0,1,0,0
                           DB 0,1,0,0,1,1,1,0,0,1,0
                           DB 1,0,1,1,1,1,1,1,1,0,1
                           DB 1,0,0,0,1,1,1,0,0,0,1
                           DB 1,0,1,0,0,0,0,0,1,0,1
                           DB 0,0,0,1,0,0,1,1,0,0,0
    
    ; === BALAS ENEMIGAS ===
    MAX_BALAS_ENEMIGAS EQU 3           ; Maximo de balas enemigas simultaneas
    balas_enemigas_activas DB MAX_BALAS_ENEMIGAS DUP(0)    ; Estado de cada bala
    balas_enemigas_x       DW MAX_BALAS_ENEMIGAS DUP(0)    ; Posiciones X
    balas_enemigas_y       DW MAX_BALAS_ENEMIGAS DUP(0)    ; Posiciones Y
    
    ; === BARRERAS ===
    cantidad_barreras  EQU 4           ; Numero de barreras
    barrera_y          DW 155          ; Posicion eje Y de las barreras
    barrera_x          DW 30, 100, 170, 240    ; Posiciones eje X de cada barrera
    barrera_ancho      EQU 22          ; Ancho de cada barrera
    barrera_alto       EQU 16          ; Alto de cada barrera
    
    ; Sprite de la barrera (22x16 pixels)
    barrera_sprite     DB 0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0
                       DB 0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0
                       DB 0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0
                       DB 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
                       DB 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
                       DB 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
                       DB 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
                       DB 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
                       DB 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
                       DB 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
                       DB 1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,1,1,1,1,1,1
                       DB 1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,1
                       DB 1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1
                       DB 1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1
                       DB 1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1
                       DB 1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1
    
    ; Salud de cada barrera (se reduce con cada impacto)
    barrera_salud      DB 15, 15, 15, 15
    
    ; === VARIABLES DE CONTROL DEL JUEGO ===
    contador_ticks     DW 0            ; Contador de frames del juego
    retraso_mov_enemigos DW 15         ; Velocidad de movimiento de enemigos
    retraso_disparo    DW 0            ; Contador para disparo enemigo
    contador_frames    DW 0            ; Contador de frames para animaciones
    
    temporizador_invencibilidad DW 0   
    
    juego_terminado    DB 0            ; 1=juego perdido
    juego_ganado       DB 0            ; 1=todos los enemigos eliminados
    
    ; === COLORES ===
    COLOR_JUGADOR      EQU 10          ; Verde claro
    COLOR_ENEMIGO      EQU 12          ; Rojo 
    COLOR_BALA         EQU 15          ; Blanco
    COLOR_BARRERA      EQU 2           ; Verde
    COLOR_FONDO        EQU 0           ; Negro
    COLOR_VIDAS        EQU 10          ; Verde claro
    
    COLOR_ENEMIGO_COMPLETO  EQU 12     ; Rojo claro (3 puntos de vida)
    COLOR_ENEMIGO_DANADO    EQU 14     ; Amarillo (2 puntos de vida)
    COLOR_ENEMIGO_CRITICO   EQU 9      ; Azul claro (1 punto de vida)
    
    color_enemigo_temp DB 0            ; color del enemigo

.CODE
; ===================================================================
; PROCEDIMIENTO PRINCIPAL
; ===================================================================
MAIN PROC
    ; Inicializar segmento de datos
    MOV AX, @DATA
    MOV DS, AX
    
    ; Establecer modo de video 13h 
    MOV AH, 0
    MOV AL, 13h
    INT 10h
    
    ; Ocultar cursor de texto
    MOV AH, 1
    MOV CH, 20h
    INT 10h
    
bucle_juego:
    ; Verificar si el juego ha terminado
    CMP juego_terminado, 1
    JE mostrar_derrota
    CMP juego_ganado, 1
    JE mostrar_victoria
    
    ; Actualizar logica del juego
    CALL leer_teclado
    CALL actualizar_juego
    CALL dibujar_pantalla
    CALL dibujar_puntaje_simple
    CALL esperar_vsync
    
    ; Incrementar contadores
    INC contador_ticks
    INC contador_frames
    
    JMP bucle_juego
    
mostrar_victoria:
    ; Limpiar pantalla a negro
    PUSH AX
    PUSH CX
    PUSH DI
    PUSH ES
    
    MOV AX, 0A000h
    MOV ES, AX
    XOR DI, DI
    MOV AL, 0
    MOV CX, 64000
    REP STOSB
    
    POP ES
    POP DI
    POP CX
    POP AX
    
    ; Mostrar mensaje de victoria centrado
    MOV AH, 02h
    MOV BH, 0
    MOV DH, 12
    MOV DL, 15
    INT 10h
    
    MOV AH, 09h
    LEA DX, texto_victoria
    INT 21h
    
    JMP fin_juego
    
mostrar_derrota:
    ; Limpiar pantalla a negro
    PUSH AX
    PUSH CX
    PUSH DI
    PUSH ES
    
    MOV AX, 0A000h
    MOV ES, AX
    XOR DI, DI
    MOV AL, 0
    MOV CX, 64000
    REP STOSB
    
    POP ES
    POP DI
    POP CX
    POP AX
    
    ; Mostrar mensaje de derrota centrado
    MOV AH, 02h
    MOV BH, 0
    MOV DH, 12
    MOV DL, 16
    INT 10h
    
    MOV AH, 09h
    LEA DX, texto_derrota
    INT 21h
    
fin_juego:
    ; Esperar una tecla antes de salir
    MOV AH, 0
    INT 16h
    
    ; Restaurar modo de video a texto
    MOV AH, 0
    MOV AL, 3
    INT 10h
    
    ; Terminar programa
    MOV AH, 4Ch
    INT 21h
MAIN ENDP

; ===================================================================
; PROCEDIMIENTO: dibujar_puntaje_simple
; Muestra el puntaje en la esquina superior derecha usando texto
; ===================================================================
dibujar_puntaje_simple PROC
    PUSH AX
    PUSH BX
    PUSH DX
    
    ; Posicionar cursor en esquina superior derecha
    MOV AH, 02h
    MOV BH, 0
    MOV DH, 0           ; Fila 0
    MOV DL, 30          ; Columna 30
    INT 10h
    
    ; Imprimir etiqueta "SCORE: "
    MOV AH, 09h
    LEA DX, texto_puntaje
    INT 21h
    
    ; Convertir y mostrar el numero
    MOV AX, jugador_puntaje
    CALL imprimir_numero
    
    POP DX
    POP BX
    POP AX
    RET
dibujar_puntaje_simple ENDP

; ===================================================================
; PROCEDIMIENTO: imprimir_numero
; Convierte un numero en AX a ASCII y lo imprime
; Entrada: AX = numero a imprimir
; ===================================================================
imprimir_numero PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    
    MOV CX, 0           ; Contador de digitos
    MOV BX, 10          ; Base decimal
    
dividir_loop:
    ; Dividir numero por 10
    XOR DX, DX
    DIV BX
    PUSH DX             ; Guardar digito en la pila
    INC CX              ; Incrementar contador
    CMP AX, 0
    JNE dividir_loop
    
imprimir_loop:
    ; Sacar digitos de la pila e imprimirlos
    POP DX
    ADD DL, '0'         ; Convertir a ASCII
    MOV AH, 02h
    INT 21h
    LOOP imprimir_loop
    
    POP DX
    POP CX
    POP BX
    POP AX
    RET
imprimir_numero ENDP

; ===================================================================
; PROCEDIMIENTO: esperar_vsync
; Sincroniza con el refresco vertical del monitor para evitar parpadeo
; ===================================================================
esperar_vsync PROC
    PUSH AX
    PUSH DX
    
    MOV DX, 3DAh        
esperar_vsync1:
    IN AL, DX
    TEST AL, 8
    JNZ esperar_vsync1
    
esperar_vsync2:
    IN AL, DX
    TEST AL, 8
    JZ esperar_vsync2
    
    POP DX
    POP AX
    RET
esperar_vsync ENDP

; ===================================================================
; PROCEDIMIENTO: leer_teclado para los controles
; Lee el teclado y actualiza el estado del jugador
; ===================================================================
leer_teclado PROC
    ; Verificar si hay tecla presionada
    MOV AH, 1
    INT 16h
    JZ no_hay_tecla
    
    ; Leer tecla del buffer
    MOV AH, 0
    INT 16h
    
    ; ESC = terminar juego
    CMP AL, 27
    JNE verificar_izquierda
    MOV juego_terminado, 1
    RET
    
verificar_izquierda:
    ; Flecha izquierda
    CMP AH, 4Bh
    JNE verificar_derecha
    CMP jugador_x, 5
    JLE no_hay_tecla
    SUB jugador_x, 3
    JMP no_hay_tecla
    
verificar_derecha:
    ; Flecha derecha
    CMP AH, 4Dh
    JNE verificar_espacio
    MOV AX, jugador_x
    ADD AX, jugador_ancho
    CMP AX, ANCHO_PANTALLA - 5
    JGE no_hay_tecla
    ADD jugador_x, 3
    JMP no_hay_tecla
    
verificar_espacio:
    ; Espacio = disparar
    CMP AL, ' '
    JNE no_hay_tecla
    CMP bala_activa, 0
    JNE no_hay_tecla
    
    ; Activar bala
    MOV bala_activa, 1
    MOV AX, jugador_x
    ADD AX, jugador_ancho / 2
    MOV bala_x, AX
    MOV AX, jugador_y
    SUB AX, 2
    MOV bala_y, AX
    
no_hay_tecla:
    RET
leer_teclado ENDP

; ===================================================================
; PROCEDIMIENTO: actualizar_juego
; Actualiza la logica del juego (movimiento, colisiones, etc.)
; ===================================================================
actualizar_juego PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    
    ; Actualizar temporizador de invencibilidad
    CMP temporizador_invencibilidad, 0
    JE saltar_actualizacion_invencibilidad
    DEC temporizador_invencibilidad
    
saltar_actualizacion_invencibilidad:
    ; Actualizar bala del jugador
    CMP bala_activa, 0
    JE saltar_bala_jugador
    MOV AX, bala_y
    SUB AX, bala_velocidad
    MOV bala_y, AX
    CMP AX, 0
    JG saltar_bala_jugador
    MOV bala_activa, 0
    
saltar_bala_jugador:
    ; Mover enemigos cada N frames
    MOV AX, contador_frames
    MOV DX, 0
    MOV BX, retraso_mov_enemigos
    DIV BX
    CMP DX, 0
    JNE saltar_movimiento_enemigos
    
    CALL mover_enemigos
    
saltar_movimiento_enemigos:
    ; Actualizar balas enemigas
    CALL actualizar_balas_enemigas
    
    ; Disparar bala enemiga
    DEC retraso_disparo
    CMP retraso_disparo, 0
    JG saltar_disparo_enemigo
    MOV retraso_disparo, 40
    CALL enemigo_disparar
    
saltar_disparo_enemigo:
    ; Verificar colisiones
    CALL verificar_colisiones
    
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
actualizar_juego ENDP

; ===================================================================
; PROCEDIMIENTO: mover_enemigos
; Mueve la formacion de enemigos de izquierda a derecha
; ===================================================================
mover_enemigos PROC
    PUSH AX
    PUSH BX
    PUSH CX
    
    MOV BX, 0           
    MOV CX, 55          ; Total de enemigos
    MOV SI, 0
    
verificar_limites:
    ; Solo verificar enemigos vivos
    CMP enemigo_vivo[SI], 0
    JE siguiente_limite
    
    PUSH CX
    CALL obtener_enemigo_x
    POP CX
    
    ; Verificar limite segun direccion
    CMP enemigo_direccion, 1
    JE verificar_limite_derecho
    CMP AX, 5
    JLE toco_limite
    JMP siguiente_limite
    
verificar_limite_derecho:
    ADD AX, enemigo_ancho
    CMP AX, ANCHO_PANTALLA - 5
    JGE toco_limite
    JMP siguiente_limite
    
toco_limite:
    MOV BX, 1           ; toca el borde
    
siguiente_limite:
    INC SI
    LOOP verificar_limites
    
    ; Si toco borde: cambiar direccion y bajar una linea
    CMP BX, 1
    JNE solo_mover
    NEG enemigo_direccion
    ADD enemigo_base_y, 8
    
solo_mover:
    ; Mover formacion horizontalmente
    MOV AX, enemigo_offset_x
    ADD AX, enemigo_direccion
    MOV enemigo_offset_x, AX
    
    POP CX
    POP BX
    POP AX
    RET
mover_enemigos ENDP

; ===================================================================
; PROCEDIMIENTO: obtener_enemigo_x
; Calcula la posicion X de un enemigo segun su indice
; Entrada: SI = indice del enemigo (0-54) por la cantidad de enemigos
; Salida: AX = posicion X
; ===================================================================
obtener_enemigo_x PROC
    PUSH BX
    PUSH DX
    
    ; Calcular columna: indice MOD 11
    MOV AX, SI
    MOV BL, columnas_enemigos
    DIV BL
    MOV BL, AH          ; AH = resto (columna)
    MOV BH, 0
    
    ; Calcular X = columna * espaciado + base + offset
    MOV AX, BX
    MOV DX, enemigo_espacio_x
    MUL DX
    ADD AX, enemigo_base_x
    ADD AX, enemigo_offset_x
    
    POP DX
    POP BX
    RET
obtener_enemigo_x ENDP

; ===================================================================
; PROCEDIMIENTO: obtener_enemigo_y
; Calcula la posicion Y de un enemigo segun su indice
; Entrada: SI = indice del enemigo (0-54)
; Salida: AX = posicion Y
; ===================================================================
obtener_enemigo_y PROC
    PUSH BX
    PUSH DX
    
    ; Calcular fila: indice DIV 11
    MOV AX, SI
    MOV BL, columnas_enemigos
    DIV BL
    MOV BL, AL          ; AL = cociente (fila)
    MOV BH, 0
    
    ; Calcular Y = fila * espaciado + base
    MOV AX, BX
    MOV DX, enemigo_espacio_y
    MUL DX
    ADD AX, enemigo_base_y
    
    POP DX
    POP BX
    RET
obtener_enemigo_y ENDP

; ===================================================================
; PROCEDIMIENTO: enemigo_disparar
; Hace que un enemigo aleatorio dispare una bala
; ===================================================================
enemigo_disparar PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    
    ; Buscar slot libre para bala
    MOV CX, MAX_BALAS_ENEMIGAS
    MOV SI, 0
    
buscar_slot:
    CMP balas_enemigas_activas[SI], 0
    JE slot_encontrado
    INC SI
    LOOP buscar_slot
    JMP disparo_terminado
    
slot_encontrado:
    ; Seleccionar enemigo aleatorio (basado en tick_count)
    MOV AX, contador_ticks
    MOV BL, 55
    DIV BL
    MOV BL, AH
    MOV BH, 0
    MOV DI, BX
    
    ; Buscar enemigo vivo
    MOV CX, 55
buscar_vivo:
    CMP enemigo_vivo[DI], 1
    JE encontrado_vivo
    INC DI
    CMP DI, 55
    JL sin_envolver
    MOV DI, 0
sin_envolver:
    LOOP buscar_vivo
    JMP disparo_terminado
    
encontrado_vivo:
    ; Obtener posicion del enemigo
    PUSH SI
    MOV SI, DI
    CALL obtener_enemigo_x
    MOV BX, AX
    CALL obtener_enemigo_y
    POP SI
    
    ; Crear bala
    MOV balas_enemigas_activas[SI], 1
    ADD BX, enemigo_ancho / 2
    PUSH SI
    SHL SI, 1
    MOV balas_enemigas_x[SI], BX
    ADD AX, enemigo_alto
    MOV balas_enemigas_y[SI], AX
    POP SI
    
disparo_terminado:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
enemigo_disparar ENDP

; ===================================================================
; PROCEDIMIENTO: actualizar_balas_enemigas
; Actualiza la posicion de todas las balas enemigas
; ===================================================================
actualizar_balas_enemigas PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI
    
    MOV CX, MAX_BALAS_ENEMIGAS
    MOV SI, 0
    
actualizar_be:
    CMP balas_enemigas_activas[SI], 0
    JE siguiente_be
    
    ; Mover bala hacia abajo
    PUSH SI
    SHL SI, 1
    MOV AX, balas_enemigas_y[SI]
    ADD AX, 2
    MOV balas_enemigas_y[SI], AX
    CMP AX, ALTO_PANTALLA
    POP SI
    JL siguiente_be
    MOV balas_enemigas_activas[SI], 0
    
siguiente_be:
    INC SI
    LOOP actualizar_be
    
    POP SI
    POP CX
    POP BX
    POP AX
    RET
actualizar_balas_enemigas ENDP

; ===================================================================
; PROCEDIMIENTO: verificar_colisiones
; Detecta y procesa todas las colisiones del juego
; ===================================================================
verificar_colisiones PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    
    ; Verificar colision bala jugador con barreras
    CMP bala_activa, 0
    JE verificar_balas_enemigas_barreras
    CALL verificar_impacto_barrera
    
verificar_balas_enemigas_barreras:
    CALL verificar_balas_enemigas_vs_barreras
    
verificar_enemigos:
    ; Verificar colision bala jugador con enemigos
    CMP bala_activa, 0
    JE verificar_impacto_jugador
    
    MOV CX, 55
    MOV SI, 0
    
verificar_enemigo:
    CMP enemigo_vivo[SI], 0
    JE siguiente_colision
    
    ; Obtener posicion del enemigo
    CALL obtener_enemigo_x
    MOV BX, AX
    CALL obtener_enemigo_y
    MOV DX, AX
    
    ; Verificar colision en X
    MOV AX, bala_x
    CMP AX, BX
    JL siguiente_colision
    ADD BX, enemigo_ancho
    CMP AX, BX
    JG siguiente_colision
    
    ; Verificar colision en Y
    MOV AX, bala_y
    CMP AX, DX
    JL siguiente_colision
    ADD DX, enemigo_alto
    CMP AX, DX
    JG siguiente_colision
    
    ; Colision detectada: reducir salud
    LEA BX, enemigo_salud
    ADD BX, SI
    DEC BYTE PTR [BX]
    MOV bala_activa, 0
    
    ; Si salud = 0, eliminar enemigo
    CMP BYTE PTR [BX], 0
    JG siguiente_colision
    
    ; Sumar puntos
    PUSH SI
    LEA BX, puntos_puntaje
    ADD BX, SI
    MOV AL, [BX]
    MOV AH, 0
    ADD jugador_puntaje, AX
    POP SI
    
    ; Marcar enemigo como muerto
    MOV enemigo_vivo[SI], 0
    DEC contador_enemigos
    CMP contador_enemigos, 0
    JNE siguiente_colision
    MOV juego_ganado, 1
    
siguiente_colision:
    INC SI
    LOOP verificar_enemigo
    
verificar_impacto_jugador:
    ; Solo verificar si no hay  todavia
    CMP temporizador_invencibilidad, 0
    JNE saltar_todas_verificaciones
    
    MOV CX, MAX_BALAS_ENEMIGAS
    MOV SI, 0
    
verificar_be_jugador:
    CMP balas_enemigas_activas[SI], 0
    JE siguiente_verificacion_be
    
    ; Obtener posicion de la bala
    PUSH SI
    SHL SI, 1
    MOV AX, balas_enemigas_x[SI]
    MOV BX, balas_enemigas_y[SI]
    POP SI
    
    ; Verificar colision en X
    CMP AX, jugador_x
    JL siguiente_verificacion_be
    PUSH AX
    MOV AX, jugador_x
    ADD AX, jugador_ancho
    MOV DX, AX
    POP AX
    CMP AX, DX
    JG siguiente_verificacion_be
    
    ; Verificar colision en Y
    CMP BX, jugador_y
    JL siguiente_verificacion_be
    PUSH BX
    MOV BX, jugador_y
    ADD BX, jugador_alto
    MOV DX, BX
    POP BX
    CMP BX, DX
    JG siguiente_verificacion_be
    
    ; Colision: perder vida
    MOV balas_enemigas_activas[SI], 0
    DEC jugador_vidas
    MOV temporizador_invencibilidad, 60
    
    CMP jugador_vidas, 0
    JNE siguiente_verificacion_be
    MOV juego_terminado, 1
    
siguiente_verificacion_be:
    INC SI
    LOOP verificar_be_jugador
    
saltar_todas_verificaciones:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
verificar_colisiones ENDP

; ===================================================================
; PROCEDIMIENTO: verificar_impacto_barrera
; Verifica si la bala del jugador impacta una barrera
; ===================================================================
verificar_impacto_barrera PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    ; Verificar si esta en el rango Y de las barreras
    MOV AX, bala_y
    CMP AX, 155
    JL vib_fin
    CMP AX, 171
    JG vib_fin

    MOV CX, 4           ; 4 barreras
    MOV DI, 0

vib_bucle:
    ; Obtener X de la barrera
    PUSH DI
    SHL DI, 1
    MOV BX, barrera_x[DI]
    POP DI

    ; Verificar si esta en el rango X
    MOV DX, bala_x
    CMP DX, BX
    JL vib_siguiente
    ADD BX, 22
    CMP DX, BX
    JGE vib_siguiente

    ; Verificar salud de la barrera
    LEA BX, barrera_salud
    ADD BX, DI
    CMP BYTE PTR [BX], 0
    JLE vib_siguiente

    ; Barrera aun tiene salud: absorber bala
    DEC BYTE PTR [BX]
    MOV bala_activa, 0
    JMP vib_fin

vib_siguiente:
    INC DI
    LOOP vib_bucle

vib_fin:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
verificar_impacto_barrera ENDP

; ===================================================================
; PROCEDIMIENTO: verificar_balas_enemigas_vs_barreras
; Verifica si las balas enemigas impactan las barreras
; ===================================================================
verificar_balas_enemigas_vs_barreras PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV CX, MAX_BALAS_ENEMIGAS
    MOV SI, 0

vbevb_bucle:
    CMP balas_enemigas_activas[SI], 0
    JE vbevb_siguiente_bala

    ; Cargar posicion de la bala
    PUSH SI
    SHL SI, 1
    MOV AX, balas_enemigas_x[SI]
    MOV BX, balas_enemigas_y[SI]
    POP SI

    ; Verificar rango Y
    CMP BX, 155
    JL vbevb_siguiente_bala
    CMP BX, 171
    JG vbevb_siguiente_bala

    ; Guardar estado
    PUSH CX
    PUSH SI
    PUSH AX
    PUSH BX

    MOV CX, 4
    MOV DI, 0

vbevb_bucle_barrera:
    PUSH DI
    SHL DI, 1
    MOV DX, barrera_x[DI]
    POP DI

    ; Verificar rango X
    CMP AX, DX
    JL vbevb_siguiente_barrera
    ADD DX, 22
    CMP AX, DX
    JGE vbevb_siguiente_barrera

    ; Verificar salud de la barrera
    LEA DX, barrera_salud
    ADD DX, DI
    PUSH BX
    MOV BX, DX
    CMP BYTE PTR [BX], 0
    JLE vbevb_dejar_pasar

    ; Barrera tiene salud: absorber bala
    DEC BYTE PTR [BX]
    POP BX

    ; Restaurar y consumir bala
    POP BX
    POP AX
    POP SI
    MOV balas_enemigas_activas[SI], 0
    POP CX
    JMP vbevb_siguiente_bala

vbevb_dejar_pasar:
    POP BX
    JMP vbevb_siguiente_barrera

vbevb_siguiente_barrera:
    INC DI
    LOOP vbevb_bucle_barrera

    ; Restaurar si no hubo colision
    POP BX
    POP AX
    POP SI
    POP CX

vbevb_siguiente_bala:
    INC SI
    LOOP vbevb_bucle

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
verificar_balas_enemigas_vs_barreras ENDP

; ===================================================================
; PROCEDIMIENTO: dibujar_pantalla
; Dibuja todos los elementos del juego en la pantalla
; ===================================================================
dibujar_pantalla PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH ES
    
    ; Limpiar pantalla (rellenar de negro)
    MOV AX, 0A000h      ; Segmento de memoria de video
    MOV ES, AX
    XOR DI, DI
    MOV AL, COLOR_FONDO
    MOV CX, 64000       ; 320x200 pixels
    REP STOSB
    
    ; Dibujar elementos del juego
    CALL dibujar_barreras
    CALL dibujar_enemigos
    
    ; Dibujar jugador (con parpadeo si esta invencible)
    CMP temporizador_invencibilidad, 0
    JE dibujar_jugador_normal
    MOV AX, contador_frames
    AND AX, 4
    CMP AX, 0
    JE saltar_dibujo_jugador_invencible
    
dibujar_jugador_normal:
    CALL dibujar_jugador
    
saltar_dibujo_jugador_invencible:
    ; Dibujar bala del jugador
    CMP bala_activa, 0
    JE saltar_dibujo_bala
    MOV AX, bala_x
    MOV BX, bala_y
    MOV CL, COLOR_BALA
    CALL dibujar_pixel
    DEC BX
    CALL dibujar_pixel
    DEC BX
    CALL dibujar_pixel
    
saltar_dibujo_bala:
    ; Dibujar balas enemigas y HUD
    CALL dibujar_balas_enemigas
    CALL dibujar_hud_vidas
    
    POP ES
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
dibujar_pantalla ENDP

; ===================================================================
; PROCEDIMIENTO: dibujar_hud_vidas
; Dibuja los iconos de vidas restantes en la esquina superior izquierda
; ===================================================================
dibujar_hud_vidas PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    
    MOV CL, jugador_vidas
    MOV CH, 0
    CMP CX, 0
    JLE dhv_fin
    
    MOV DX, 5           ; X inicial
    MOV BX, 5           ; Y inicial
    
dhv_bucle:
    PUSH CX
    PUSH DX
    PUSH BX
    
    LEA SI, icono_vida
    MOV CX, 4           ; Alto del icono
    
dhv_fila:
    PUSH CX
    MOV CX, 5           ; Ancho del icono
    MOV AX, DX
    
dhv_columna:
    PUSH CX
    MOV CL, [SI]
    INC SI
    CMP CL, 0
    JE dhv_saltar_pixel
    MOV CL, COLOR_VIDAS
    CALL dibujar_pixel
    
dhv_saltar_pixel:
    INC AX
    POP CX
    LOOP dhv_columna
    
    INC BX
    POP CX
    LOOP dhv_fila
    
    POP BX
    POP DX
    ADD DX, 8           ; Espaciado entre iconos
    POP CX
    LOOP dhv_bucle
    
dhv_fin:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
dibujar_hud_vidas ENDP

; ===================================================================
; PROCEDIMIENTO: dibujar_jugador
; Dibuja el sprite de la nave del jugador
; ===================================================================
dibujar_jugador PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    
    LEA SI, jugador_sprite
    MOV CX, jugador_alto
    MOV DX, jugador_x
    MOV BX, jugador_y
    
dibujar_jugador_fila:
    PUSH CX
    MOV CX, jugador_ancho
    MOV AX, DX
    
dibujar_jugador_columna:
    PUSH CX
    MOV CL, [SI]
    INC SI
    CMP CL, 0
    JE saltar_pixel_jugador
    MOV CL, COLOR_JUGADOR
    CALL dibujar_pixel
    
saltar_pixel_jugador:
    INC AX
    POP CX
    LOOP dibujar_jugador_columna
    
    INC BX
    POP CX
    LOOP dibujar_jugador_fila
    
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
dibujar_jugador ENDP

; ===================================================================
; PROCEDIMIENTO: dibujar_enemigos
; Dibuja todos los enemigos vivos con sus sprites correspondientes
; ===================================================================
dibujar_enemigos PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    
    MOV CX, 55          ; Total de enemigos
    MOV DI, 0
    
bucle_dibujar_enemigo:
    CMP enemigo_vivo[DI], 0
    JNE de_dibujarlo
    JMP saltar_dibujo_enemigo
    
de_dibujarlo:
    PUSH CX
    PUSH DI
    
    ; Obtener posicion del enemigo
    MOV SI, DI
    CALL obtener_enemigo_x
    MOV DX, AX
    MOV SI, DI
    CALL obtener_enemigo_y
    MOV BX, AX
    
    ; Seleccionar sprite segun salud
    CALL seleccionar_sprite_enemigo
    
    ; Dibujar sprite
    PUSH BX
    PUSH DX
    MOV CX, enemigo_alto
    
dibujar_en_fila:
    PUSH CX
    MOV CX, enemigo_ancho
    MOV AX, DX
    
dibujar_en_columna:
    PUSH CX
    PUSH AX
    MOV AL, [SI]
    INC SI
    CMP AL, 0
    POP AX
    JE saltar_pixel_en
    
    PUSH SI
    MOV CL, color_enemigo_temp
    CALL dibujar_pixel
    POP SI
    
saltar_pixel_en:
    INC AX
    POP CX
    LOOP dibujar_en_columna
    
    INC BX
    POP CX
    LOOP dibujar_en_fila
    
    POP DX
    POP BX
    POP DI
    POP CX
    
saltar_dibujo_enemigo:
    INC DI
    LOOP bucle_dibujar_enemigo
    
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
dibujar_enemigos ENDP

; ===================================================================
; PROCEDIMIENTO: seleccionar_sprite_enemigo
; Selecciona el sprite correcto segun la salud del enemigo
; Entrada: DI = indice del enemigo
; Salida: SI = puntero al sprite, color_enemigo_temp = color
; ===================================================================
seleccionar_sprite_enemigo PROC
    PUSH AX
    PUSH BX
    PUSH DI
    
    ; Obtener salud del enemigo
    PUSH DI
    LEA BX, enemigo_salud
    ADD BX, DI
    MOV AL, [BX]
    POP DI
    
    ; Salud = 3 (completo)
    CMP AL, 3
    JNE ses_verificar2
    ; Seleccionar sprite segun fila
    MOV AX, DI
    MOV BL, columnas_enemigos
    DIV BL
    CMP AL, 4
    JE ses_s3
    CMP AL, 2
    JGE ses_s2
    LEA SI, enemigo_sprite1
    JMP ses_completo
ses_s2:
    LEA SI, enemigo_sprite2
    JMP ses_completo
ses_s3:
    LEA SI, enemigo_sprite3
ses_completo:
    MOV AL, COLOR_ENEMIGO_COMPLETO
    MOV color_enemigo_temp, AL
    JMP ses_fin
    
ses_verificar2:
    ; Salud = 2 (danado)
    CMP AL, 2
    JNE ses_critico
    LEA SI, enemigo_sprite_danado
    MOV AL, COLOR_ENEMIGO_DANADO
    MOV color_enemigo_temp, AL
    JMP ses_fin
    
ses_critico:
    ; Salud = 1 (critico)
    LEA SI, enemigo_sprite_critico
    MOV AL, COLOR_ENEMIGO_CRITICO
    MOV color_enemigo_temp, AL
    
ses_fin:
    POP DI
    POP BX
    POP AX
    RET
seleccionar_sprite_enemigo ENDP

; ===================================================================
; PROCEDIMIENTO: dibujar_balas_enemigas
; Dibuja todas las balas enemigas activas
; ===================================================================
dibujar_balas_enemigas PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI
    
    MOV CX, MAX_BALAS_ENEMIGAS
    MOV SI, 0
    
bucle_dibujar_be:
    CMP balas_enemigas_activas[SI], 0
    JE saltar_dibujo_be
    
    ; Obtener posicion de la bala
    PUSH SI
    SHL SI, 1
    MOV AX, balas_enemigas_x[SI]
    MOV BX, balas_enemigas_y[SI]
    POP SI
    
    ; Dibujar 3 pixels verticales
    PUSH CX
    MOV CL, COLOR_ENEMIGO
    CALL dibujar_pixel
    INC BX
    CALL dibujar_pixel
    INC BX
    CALL dibujar_pixel
    POP CX
    
saltar_dibujo_be:
    INC SI
    LOOP bucle_dibujar_be
    
    POP SI
    POP CX
    POP BX
    POP AX
    RET
dibujar_balas_enemigas ENDP

; ===================================================================
; PROCEDIMIENTO: dibujar_barreras
; Dibuja todas las barreras protectoras
; ===================================================================
dibujar_barreras PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    
    MOV DI, 0
    
bucle_dibujar_barrera:
    CMP DI, 4
    JGE dbar_fin
    
    ; Verificar si la barrera tiene salud
    LEA SI, barrera_salud
    ADD SI, DI
    CMP BYTE PTR [SI], 0
    JLE dbar_saltar
    
    ; Obtener posicion X de la barrera
    PUSH DI
    SHL DI, 1
    MOV DX, barrera_x[DI]
    POP DI
    MOV BX, 155
    
    ; Dibujar sprite de la barrera
    LEA SI, barrera_sprite
    PUSH DI
    MOV CX, 16          ; Alto de la barrera
    
dbar_fila:
    PUSH CX
    MOV CX, 22          ; Ancho de la barrera
    MOV AX, DX
    
dbar_columna:
    PUSH CX
    MOV CL, [SI]
    INC SI
    CMP CL, 0
    JE dbar_saltar_pixel
    MOV CL, COLOR_BARRERA
    CALL dibujar_pixel
    
dbar_saltar_pixel:
    INC AX
    POP CX
    LOOP dbar_columna
    
    INC BX
    POP CX
    LOOP dbar_fila
    
    POP DI
    
dbar_saltar:
    INC DI
    JMP bucle_dibujar_barrera
    
dbar_fin:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
dibujar_barreras ENDP

; ===================================================================
; PROCEDIMIENTO: dibujar_pixel
; Dibuja un pixel en la pantalla en modo 13h
; Entrada: AX = X, BX = Y, CL = color
; ===================================================================
dibujar_pixel PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH DI
    PUSH ES
    
    ; Verificar limites de pantalla
    CMP AX, 0
    JL pixel_terminado
    CMP AX, ANCHO_PANTALLA
    JAE pixel_terminado
    CMP BX, 0
    JL pixel_terminado
    CMP BX, ALTO_PANTALLA
    JAE pixel_terminado
    
    ; Calcular offset: Y * 320 + X
    PUSH AX
    MOV AX, BX
    MOV BX, 320
    MUL BX
    POP BX
    ADD AX, BX
    MOV DI, AX
    
    ; Escribir pixel en memoria de video
    MOV AX, 0A000h
    MOV ES, AX
    MOV AL, CL
    MOV ES:[DI], AL
    
pixel_terminado:
    POP ES
    POP DI
    POP DX
    POP BX
    POP AX
    RET
dibujar_pixel ENDP

END MAIN