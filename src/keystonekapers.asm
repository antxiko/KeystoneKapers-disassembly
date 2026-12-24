; ==========================================================================
; Keystone Kapers - 16 KB, vistos dos veces en el volcado de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB", la direccion de INIT (0x0010) y ceros
;   0x0000..0x0010  (16 bytes)
DATA_cabecera:
	defb 041h,042h	; 0000
	defw 00010h	; 0002  -> init
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0004  ............

; ======================================================================
; CODIGO 0x0010..0x0013  (3 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; El cartucho ocupa la pagina 0 en lugar de la BIOS: 0x0010 (INIT), 0x0038 (interrupcion) y 0x0066 (NMI) son suyos.
; Memoria (RAM):
; E002 disparo, E003 direcciones (bit 0 arriba, 1 derecha, 2 abajo, 3 izquierda), E00C aviso de cuadro nuevo
; E00D-E034 los cuatro canales de sonido, 10 bytes cada uno
; E035 Kelly, E040 el ladron, E04B-E0CE los estorbos (4 plantas x 3), E0CF el ascensor: 11 bytes por objeto:
; +0 tipo (bit 7: es de sprites)  +1 estado  +2/3 forma  +4 X  +5 Y  +6 postura  +7 movimiento
; +8 primer sprite  +9 fotograma  +A paso del movimiento
; E0E4-E163 copia de la tabla de sprites, que se vuelca en cada cuadro
; E164 fase (1 a 4), E166 pantalla a la que va Kelly, E167 pantalla que se ve, E168 pantalla del ladron
; E16A nivel (0 el primero), E171/E172/E173 planta del ladron, de Kelly y del ascensor
; Plantas: 0 la baja, 1 la primera, 2 la segunda, 3 la azotea. Pantallas: 0 la de la izquierda, 7 la de la derecha
; E178 espera del principio, E179 demostracion, E17F-E19E lo que hay en cada planta y pantalla
; E19F-E1A7 la plantilla de cada clase, E1A8 vidas de reserva, E1A9 tiempo, E1AA-E1AC puntos (BCD)
; E1AE marcador lleno, E1C2/E1C3 cuenta y estado del ascensor
; ----------------------------------------------------------------------
init:		; La BIOS salta aqui con el cartucho ya puesto en 0x0000
	jp arranca		;0010

; ----------------------------------------------------------------------
; DATOS relleno_0013: 37 ceros
;   0x0013..0x0038  (37 bytes)
DATA_relleno_0013:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0013  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0023  ................
	defb 000h,000h,000h,000h,000h	; 0033

; ======================================================================
; CODIGO 0x0038..0x003b  (3 bytes)
; ======================================================================


interrupcion:		; Vector de la interrupcion del Z80 (modo 1)
	jp sirve_interrupcion		;0038

; ----------------------------------------------------------------------
; DATOS relleno_003b: 43 ceros
;   0x003b..0x0066  (43 bytes)
DATA_relleno_003b:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 003b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 004b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 005b  ...........

; ======================================================================
; CODIGO 0x0066..0x015d  (247 bytes)
; ======================================================================


nmi:		; La NMI, que el MSX no usa
	retn		;0066
arranca:		; Pone la pila, borra la RAM y pasa al titulo
	ld sp,0e20ah		;0068   ; la pila crece hacia abajo desde aqui; por encima quedan E20B-E218, del mando y la pausa
	ld hl,0e035h		;006b   ; se borra desde el objeto de Kelly...
	ld (hl),000h		;006e   ; el primer byte a cero y ldir lo arrastra
	ld de,0e036h		;0070
	ld bc,(DATA_n_ram)		;0073   ; 0x0193 bytes...
	inc b			;0077   ; ...y 0x100 mas: hasta E2C8, con la propia pila dentro
	ldir		;0078
	ld a,0ffh		;007a   ; FF: es el encendido, hay que ensenar el titulo
	push af			;007c
prepara_vdp:		; Calla el sonido, pone los registros del VDP, borra la pantalla y, si toca, ensena el titulo
	call calla_y_borra		;007d   ; tambien pone a cero lo leido del mando
	ld hl,DATA_t_sonidos		;0080   ; la tabla de sonidos
	ld b,006h		;0083   ; 0x1875 no usa ni la tabla ni este 6
	call inicia_sonido		;0085   ; los cuatro canales, parados
	ld b,000h		;0088   ; registro 0
	ld c,000h		;008a   ; SCREEN 1: un color por cada ocho caracteres
	call pon_registro		;008c
	ld b,001h		;008f   ; registro 1
	ld c,080h		;0091   ; pantalla apagada y sin interrupcion mientras se carga
	call pon_registro		;0093
	ld b,002h		;0096   ; registro 2
	ld c,006h		;0098   ; nombres en 0x1800
	call pon_registro		;009a
	ld b,003h		;009d   ; registro 3
	ld c,080h		;009f   ; colores en 0x2000
	call pon_registro		;00a1
	ld b,004h		;00a4   ; registro 4
	ld c,000h		;00a6   ; dibujos de caracteres en 0x0000
	call pon_registro		;00a8
	ld b,005h		;00ab   ; registro 5
	ld c,036h		;00ad   ; tabla de sprites en 0x1B00
	call pon_registro		;00af
	ld b,006h		;00b2   ; registro 6
	ld c,007h		;00b4   ; dibujos de sprite en 0x3800
	call pon_registro		;00b6
	ld b,007h		;00b9   ; registro 7
	ld c,000h		;00bb   ; borde transparente
	call pon_registro		;00bd
	ld hl,DATA_t_sin_sprites		;00c0   ; un 0xD0...
	ld de,01b00h		;00c3   ; ...en la Y del primer sprite: no sale ninguno
	ld bc,00001h		;00c6   ; un solo byte
	call copia_a_vram		;00c9
	ld b,007h		;00cc   ; registro 7
	ld c,0f1h		;00ce   ; letra blanca, borde negro
	call pon_registro		;00d0
	ld a,0f1h		;00d3   ; blanco sobre negro
	ld de,00020h		;00d5   ; los 32 colores
	ld hl,02000h		;00d8   ; la tabla de colores
	call rellena_vram		;00db
	ld a,020h		;00de   ; espacios
	ld de,00300h		;00e0   ; toda la pantalla
	ld hl,01800h		;00e3   ; la tabla de nombres
	call rellena_vram		;00e6
	ld bc,001d0h		;00e9   ; 58 caracteres: del espacio a la Y
	ld de,00100h		;00ec   ; a partir del 0x20
	ld hl,DATA_g_abecedario		;00ef   ; el abecedario; la Z, en 0x30C8, se queda sin copiar
	call copia_a_vram		;00f2
	pop af			;00f5   ; la marca de por donde se ha entrado
	cp 000h		;00f6   ; 0 si se vuelve a empezar con RETURN
	call nz,titulo		;00f8   ; solo al encender: el titulo
	push af			;00fb
	ld b,000h		;00fc   ; registro 0
	ld c,000h		;00fe   ; sigue en SCREEN 1
L_0100:
	call pon_registro		;0100
	ld b,001h		;0103   ; registro 1
	ld c,0a2h		;0105   ; apaga la pantalla, con sprites de 16x16 y la interrupcion en marcha
	call pon_registro		;0107
	ld hl,DATA_t_sonidos		;010a   ; la tabla de sonidos
	ld b,006h		;010d
	call inicia_sonido		;010f   ; calla los canales del titulo
	pop af			;0112   ; saca la marca
	jp partida_nueva		;0113   ; monta la partida
vuelve_a_empezar:		; RETURN en una demostracion: una partida nueva, sin titulo
	ld sp,0e20ah		;0116   ; se olvida de donde venia
	ld a,000h		;0119   ; 0: sin titulo
	push af			;011b
	jp prepara_vdp		;011c
titulo:		; Ensena el titulo 360 cuadros (seis segundos) con las bombillas del marco corriendo
	call monta_titulo		;011f   ; dibujos, letras y musica
	ld b,001h		;0122   ; registro 1
	ld c,0e2h		;0124   ; enciende la pantalla
	call pon_registro		;0126
	ld a,090h		;0129   ; 0x90 en E000 y E001, que nadie lee
	ld b,a			;012b
	xor a			;012c
	ld hl,0e000h		;012d
	ld (hl),b			;0130   ; dos bytes iguales
	inc hl			;0131
	ld (hl),b			;0132
	call lee_mando		;0133   ; lee el mando, pero no hace nada con el: el titulo no se puede saltar
	ld hl,00168h		;0136   ; 360 cuadros
	ld (0e0dch),hl		;0139   ; en E0DC, de paso
L_013C:
	ld b,001h		;013c   ; un cuadro
	call espera_cuadros		;013e
	call corren_bombillas		;0141   ; mueve las bombillas
	ld hl,(0e0dch)		;0144
	dec hl			;0147   ; uno menos
	ld (0e0dch),hl		;0148
	ld a,h			;014b   ; hasta que llegue a cero
	or l			;014c
	jr nz,L_013C		;014d
	ret			;014f
sirve_interrupcion:		; Un aviso por cuadro: apaga la peticion del VDP y pone E00C a 1
	push af			;0150
	call estado_vdp		;0151   ; lee el estado del VDP
	ld a,001h		;0154   ; cuadro nuevo
	ld (0e00ch),a		;0156
	pop af			;0159
	ei			;015a
	reti		;015b   ; vuelve al bucle, que espera en 0x08D1

; ----------------------------------------------------------------------
; DATOS t_sin_sprites: 0xD0: el final de la tabla de sprites
;   0x015d..0x015e  (1 bytes)
DATA_t_sin_sprites:
	defb 0d0h	; 015d

; ======================================================================
; CODIGO 0x015e..0x033d  (479 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL BUCLE PRINCIPAL =====
; ----------------------------------------------------------------------
partida_nueva:		; Borra la RAM del juego, carga los graficos y empieza
	ld hl,0e035h		;015e   ; de Kelly en adelante
	ld (hl),000h		;0161
	ld de,0e036h		;0163   ; el byte siguiente
	ld bc,(DATA_n_ram)		;0166   ; 0x0193 bytes: hasta E1C8
	ldir		;016a
	call carga_partida		;016c   ; graficos, marcador, ascensor y ladron
empieza_intento:		; Cada vida, cada nivel y cada demostracion entran por aqui
	ld sp,0e20ah		;016f   ; se llega con saltos desde dentro de otras rutinas: la pila se tira
	call coloca_intento		;0172   ; Kelly abajo a la derecha, el ladron en la primera planta y el botin repartido
cambia_de_pantalla:		; Pinta la pantalla en la que acaba de entrar Kelly
	call pinta_pantalla		;0175
	xor a			;0178
	ld (0e164h),a		;0179   ; la fase vuelve a empezar
L_017C:
	ld a,(0e179h)		;017c   ; en demostracion?
	cp 0ffh		;017f   ; FF es que no hay nadie jugando
	jr nz,un_cuadro		;0181   ; no: la lleva el jugador
	ld hl,0e036h		;0183   ; el estado de Kelly
	set 7,(hl)		;0186   ; bit 7: no hace caso del mando
	set 6,(hl)		;0188   ; bit 6: anda solo
	call alterna_firma		;018a   ; la firma del pie va cambiando
	ld a,(0e16ah)		;018d   ; no se cumple nunca: en demostracion el nivel va de 0 a 15
	cp 010h		;0190
	jr c,un_cuadro		;0192   ; hasta 10 sigue
	jr z,un_cuadro		;0194
	jp vuelve_a_empezar		;0196   ; volveria a empezar
un_cuadro:		; Un cuadro de juego; la fase dice a quien le toca ademas de a Kelly y a los estorbos
	call siguiente_fase		;0199   ; 1, 2, 3, 4
	ld b,001h		;019c   ; un cuadro
	call espera_cuadros		;019e
	call mueve_estorbos		;01a1   ; los estorbos y el botin
	call mueve_kelly		;01a4   ; Kelly
	call descuenta_espera		;01a7   ; la espera del principio
	ld a,(0e178h)		;01aa   ; mientras no se toque nada durante dos segundos...
	or a			;01ad
	jr nz,un_cuadro		;01ae   ; ...el tiempo, el ascensor y el ladron estan parados
	call corre_el_tiempo		;01b0   ; el tiempo
	call mueve_ascensor		;01b3   ; el ascensor
	ld a,(0e167h)		;01b6   ; la pantalla que se ve
	ld hl,0e166h		;01b9   ; y en la que esta Kelly
	cp (hl)			;01bc
	jr nz,L_01D9		;01bd   ; ha cambiado: hay que pintar otra
	ld a,(0e164h)		;01bf   ; la fase
	bit 0,a		;01c2   ; en las fases 1 y 3...
	jr z,L_01CB		;01c4   ; las pares, a otra cosa
	call mueve_ladron		;01c6   ; ...se mueve el ladron: a la mitad de ritmo que Kelly
	jr L_01D7		;01c9
L_01CB:
	cp 002h		;01cb   ; en la fase 2...
	jr nz,L_01D4		;01cd
	call pinta_radar		;01cf   ; ...el radar
	jr L_01D7		;01d2
L_01D4:
	call mira_return		;01d4   ; en la 4, mira si se quiere volver a empezar
L_01D7:
	jr L_017C		;01d7   ; otro cuadro en la misma pantalla
L_01D9:
	jr cambia_de_pantalla		;01d9   ; a pintar la nueva
siguiente_fase:		; 1, 2, 3, 4 y otra vez 1
	ld hl,0e164h		;01db
	ld a,(hl)			;01de
	and 003h		;01df   ; 4 pasa a 0
	inc a			;01e1
	ld (hl),a			;01e2
	ret			;01e3
descuenta_espera:		; Los dos segundos de gracia del principio
	ld a,(0e178h)		;01e4   ; FF: esperando
	cp 0ffh		;01e7
	jr nz,L_01FB		;01e9
	ld hl,(0e17bh)		;01eb   ; cuadros que quedan
	dec hl			;01ee
	ld (0e17bh),hl		;01ef
	ld a,h			;01f2   ; han pasado los 120
	or l			;01f3
	jr nz,L_01FB		;01f4
	ld a,000h		;01f6   ; empieza el juego aunque no se haya tocado nada
	ld (0e178h),a		;01f8   ; a partir de aqui corre todo
L_01FB:
	ret			;01fb
mira_return:		; En demostracion, RETURN empieza una partida
	ld a,(0e179h)		;01fc   ; FF: demostracion
	cp 0ffh		;01ff
	jr nz,L_020C		;0201   ; jugando no hace nada
	call tecla_return		;0203   ; la tecla
	jp nz,vuelve_a_empezar		;0206   ; pulsada: partida nueva
	ret			;0209

; ----------------------------------------------------------------------
; Nadie llega a este salto: detras de un `ret` y sin nada que lo nombre.
; ----------------------------------------------------------------------
L_020A:
	jr alterna_firma		;020a   ; sin uso
L_020C:
	ret			;020c
alterna_firma:		; Cada 128 vueltas cambia el pie: el rotulo de Activision o "Copr. 1983,1984"
	ld a,(0e17eh)		;020d   ; cuenta de 256 vueltas
	dec a			;0210   ; la cuenta da la vuelta sola: 256
	ld (0e17eh),a		;0211
	jr nz,L_0219		;0214
	call pinta_rotulo		;0216   ; en 0, el rotulo
L_0219:
	cp 080h		;0219   ; en 0x80...
	jr nz,L_0220		;021b
	call pinta_copyright		;021d   ; ...el copyright
L_0220:
	ret			;0220

; ----------------------------------------------------------------------
; ===== EL ASCENSOR =====
; Cuatro estados (E1C3): 1 viajando (128 cuadros), 2 abriendo (6), 3 abierto (120), 4 cerrando (6).
; Va de planta en planta: baja, primera, segunda, primera, baja... Nunca a la azotea.
; ----------------------------------------------------------------------
mueve_ascensor:		; Un cuadro del ascensor
	ld ix,0e0cfh		;0221   ; el objeto del ascensor
	ld a,(0e1c3h)		;0225   ; los estados 2 y 4 son los de la puerta en marcha
	bit 0,a		;0228
	call z,pinta_puerta		;022a   ; y se dibujan
	ld hl,0e1c2h		;022d   ; un cuadro menos en este estado
	dec (hl)			;0230
	ld c,(hl)			;0231   ; C = lo que queda
	ld b,(ix+001h)		;0232   ; B = bit 0 abierto, bit 1 sube
	ld a,(0e1c3h)		;0235   ; a cada estado, su rutina
	dec a			;0238
	jr z,ascensor_viaja		;0239   ; 1: viajando
	dec a			;023b
	jr z,ascensor_abre		;023c   ; 2: abriendo
	dec a			;023e
	jp z,ascensor_abierto		;023f   ; 3: abierto
	jp ascensor_cierra		;0242   ; 4: cerrando
pinta_puerta:		; Un cuadro si y otro no, la puerta a medio abrir
	ld a,(0e1c2h)		;0245
	dec a			;0248   ; el que toca de verdad: la cuenta aun no se ha descontado
	and 001h		;0249   ; los impares, nada
	ret nz			;024b
	ld a,(0e167h)		;024c   ; solo se ve en la pantalla 3
	cp 003h		;024f
	jr nz,L_0258		;0251
	call dibuja_objeto		;0253   ; dibuja y pasa de fotograma
	jr L_025F		;0256
L_0258:
	call busca_postura		;0258   ; en otra pantalla...
	inc hl			;025b
	call siguiente_fotograma		;025c   ; ...solo pasa de fotograma
L_025F:
	ret			;025f
ascensor_viaja:		; La Y sube o baja un punto cada cuatro cuadros: 32 en total, una planta
	ld a,c			;0260
	and 003h		;0261   ; uno de cada cuatro cuadros
	jr nz,L_0271		;0263
	bit 1,b		;0265   ; sentido
	jr z,L_026E		;0267
	dec (ix+005h)		;0269   ; sube
	jr L_0271		;026c
L_026E:
	inc (ix+005h)		;026e   ; baja
L_0271:
	ld a,c			;0271
	cp 028h		;0272   ; faltan 40 cuadros para llegar
	jr nz,L_028A		;0274   ; la campanilla, solo en ese cuadro
	ld a,(0e167h)		;0276   ; solo si se ve
	cp 003h		;0279
	jr nz,L_0289		;027b
	ld a,(0e179h)		;027d   ; y si se juega
	or a			;0280
	jr nz,L_0289		;0281
	ld a,00fh		;0283   ; sonido 15: la campanilla
	ld b,a			;0285
	call suena		;0286
L_0289:
	ret			;0289
L_028A:
	ld a,c			;028a
	or a			;028b   ; ha llegado
	jr nz,L_029E		;028c
	ld (hl),006h		;028e   ; seis cuadros
	ld a,002h		;0290   ; a abrir
	ld (0e1c3h),a		;0292   ; estado nuevo
	ld (ix+006h),000h		;0295   ; postura 0: los fotogramas de abrir
	ld (ix+009h),000h		;0299   ; desde el primer fotograma
	ret			;029d
L_029E:
	ret			;029e
ascensor_abre:		; Seis cuadros abriendose
	ld a,c			;029f
	cp 002h		;02a0   ; a falta de dos cuadros sale Kelly
	jr nz,L_02B5		;02a2
	ld ix,0e035h		;02a4   ; Kelly
	bit 5,(ix+001h)		;02a8   ; va dentro?
	ret z			;02ac   ; si no va, nada mas
	res 7,(ix+001h)		;02ad   ; ya vuelve a hacer caso del mando
	call dibuja_objeto		;02b1   ; y se le vuelve a ver
	ret			;02b4
L_02B5:
	or a			;02b5
	jr nz,L_02C8		;02b6
	ld (hl),078h		;02b8   ; 120 cuadros abierto
	ld a,003h		;02ba   ; estado 3
	ld (0e1c3h),a		;02bc
	set 0,(ix+001h)		;02bf   ; bit 0: se puede entrar
	ld (ix+009h),002h		;02c3   ; fotograma 2: la puerta abierta
	ret			;02c7
L_02C8:
	ret			;02c8
ascensor_abierto:		; 120 cuadros esperando
	ld a,c			;02c9
	or a			;02ca
	jr nz,L_02E1		;02cb
	ld (hl),006h		;02cd   ; seis cuadros
	ld a,004h		;02cf   ; a cerrar
	ld (0e1c3h),a		;02d1   ; estado nuevo
	res 0,(ix+001h)		;02d4   ; ya no se puede entrar
	ld (ix+006h),001h		;02d8   ; postura 1: los fotogramas de cerrar
	ld (ix+009h),000h		;02dc   ; fotograma 0
	ret			;02e0
L_02E1:
	ret			;02e1
ascensor_cierra:		; Seis cuadros cerrandose, y elige a que planta va
	ld a,c			;02e2
	cp 005h		;02e3   ; estas dos lineas no cambian nada: con 5 tampoco se cumple lo de abajo
	jr nz,L_02E8		;02e5
	ret			;02e7
L_02E8:
	ld a,c			;02e8   ; a falta de dos cuadros desaparece Kelly
	cp 002h		;02e9
	jr nz,L_02FE		;02eb
	ld ix,0e035h		;02ed   ; Kelly
	bit 5,(ix+001h)		;02f1   ; si va dentro
	ret z			;02f5   ; si no va, nada mas
	set 7,(ix+001h)		;02f6   ; bit 7: no puede salir hasta que se abra
	call esconde_objeto		;02fa   ; esconde sus sprites
	ret			;02fd
L_02FE:
	or a			;02fe
	jr nz,L_033C		;02ff
	ld (hl),080h		;0301   ; 128 cuadros de viaje
	ld a,001h		;0303   ; estado 1
	ld (0e1c3h),a		;0305
	res 0,b		;0308   ; cerrado
	ld hl,0e173h		;030a   ; la planta en la que esta
	bit 0,(hl)		;030d   ; en la primera sigue como iba
	jr nz,L_0315		;030f
	ld a,b			;0311   ; sentido de antes
	xor 002h		;0312   ; en la baja y en la segunda, da la vuelta
	ld b,a			;0314
L_0315:
	bit 1,b		;0315   ; hacia arriba o hacia abajo
	jr z,L_031C		;0317
	inc (hl)			;0319   ; una planta mas
	jr L_031D		;031a
L_031C:
	dec (hl)			;031c   ; una menos
L_031D:
	ld (ix+001h),b		;031d   ; guarda el sentido
	ld ix,0e035h		;0320   ; Kelly
	bit 5,(ix+001h)		;0324   ; Kelly va dentro?
	ret z			;0328   ; el ascensor se va vacio
	ld a,(hl)			;0329   ; la planta nueva
	ld (0e172h),a		;032a   ; cambia de planta con el
	ld a,0e0h		;032d   ; 32 puntos hacia arriba
	bit 1,b		;032f   ; con el sentido
	jr nz,L_0335		;0331
	neg		;0333   ; o hacia abajo
L_0335:
	add a,(ix+005h)		;0335
	ld (ix+005h),a		;0338   ; su Y, aunque no se le ve
	ret			;033b
L_033C:
	ret			;033c

; ----------------------------------------------------------------------
; DATOS t_plantillas: Como nace cada objeto: tipo, estado, forma (2), X, Y,
;   postura y movimiento
;   0x033d..0x03f5  (184 bytes)
DATA_t_plantillas:
	defb 080h,000h,025h,004h,07fh,08ch,000h,000h	; 033d  ..%.....
	defb 081h,003h,03dh,004h,088h,066h,003h,003h	; 0345  ..=..f..
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 034d  ........
	defb 086h,000h,04ch,004h,080h,004h,000h,000h	; 0355  ..L.....
	defb 087h,000h,052h,004h,080h,004h,000h,000h	; 035d  ..R.....
	defb 084h,000h,05eh,004h,000h,004h,000h,002h	; 0365  ..^.....
	defb 084h,000h,05eh,004h,000h,004h,000h,00ah	; 036d  ..^.....
	defb 084h,010h,05eh,004h,080h,004h,000h,002h	; 0375  ..^.....
	defb 085h,000h,064h,004h,0f0h,0eeh,000h,002h	; 037d  ..d.....
	defb 085h,000h,064h,004h,0f0h,0eeh,000h,00ah	; 0385  ..d.....
	defb 085h,000h,064h,004h,0f0h,0eeh,000h,00ch	; 038d  ..d.....
	defb 085h,000h,064h,004h,0f0h,0eeh,000h,00eh	; 0395  ..d.....
	defb 008h,000h,085h,004h,0b2h,005h,000h,000h	; 039d  ........
	defb 009h,000h,06ah,004h,04eh,005h,000h,000h	; 03a5  ..j.N...
	defb 003h,000h,0a0h,004h,080h,004h,000h,000h	; 03ad  ........
	defb 003h,010h,0a0h,004h,080h,004h,000h,000h	; 03b5  ........
	defb 003h,010h,0a0h,004h,050h,004h,000h,000h	; 03bd  ....P...
	defb 003h,000h,0a0h,004h,0b0h,004h,000h,000h	; 03c5  ........
	defb 082h,000h,058h,004h,005h,002h,000h,010h	; 03cd  ..X.....
	defb 082h,010h,058h,004h,080h,002h,000h,010h	; 03d5  ..X.....
	defb 082h,000h,058h,004h,0e1h,002h,000h,018h	; 03dd  ..X.....
	defb 082h,010h,058h,004h,080h,002h,000h,018h	; 03e5  ..X.....
	defb 00ah,002h,0abh,004h,080h,069h,000h,000h	; 03ed  .....i..

; ----------------------------------------------------------------------
; DATOS t_dir_plantillas: Las 24 plantillas, por numero; la 13 y la 15 son la
;   misma
;   0x03f5..0x0425  (48 bytes)
DATA_t_dir_plantillas:
	defw 0033dh,00345h,0034dh,00355h,0035dh,0039dh,003a5h,003adh	; 03f5
	defw 003b5h,003bdh,003c5h,00375h,00365h,0037dh,0036dh,0037dh	; 0405
	defw 00385h,0038dh,00395h,003d5h,003cdh,003e5h,003ddh,003edh	; 0415

; ----------------------------------------------------------------------
; DATOS f_kelly: Tres sprites; 6 de medio ancho y 8 de medio alto; uniforme,
;   cara y gorra, cada uno con dx, dy y color
;   0x0425..0x0431  (12 bytes)
DATA_f_kelly:
	defb 003h,006h,008h	; 0425
	defb 0f8h,0fch,004h	; 0428
	defb 0f8h,0f8h,009h	; 042b
	defb 0f8h,0f5h,001h	; 042e

; ----------------------------------------------------------------------
; DATOS f_kelly_agachado: Los mismos tres mas abajo; medio ancho 3
;   0x0431..0x043d  (12 bytes)
DATA_f_kelly_agachado:
	defb 003h,003h,008h	; 0431
	defb 0f8h,000h,004h	; 0434
	defb 0f8h,0f7h,009h	; 0437
	defb 0f8h,0f0h,001h	; 043a

; ----------------------------------------------------------------------
; DATOS f_ladron: Cuatro sprites: cara, antifaz y las rayas negras y blancas
;   del traje
;   0x043d..0x044c  (15 bytes)
DATA_f_ladron:
	defb 004h,002h,00ah	; 043d
	defb 0f8h,0f1h,009h	; 0440
	defb 0f8h,0f1h,001h	; 0443
	defb 0f8h,001h,001h	; 0446
	defb 0f8h,001h,00fh	; 0449

; ----------------------------------------------------------------------
; DATOS f_bolsa: Un sprite amarillo
;   0x044c..0x0452  (6 bytes)
DATA_f_bolsa:
	defb 001h,004h,002h	; 044c
	defb 0f8h,0f2h,00bh	; 044f

; ----------------------------------------------------------------------
; DATOS f_maletin: Un sprite azul
;   0x0452..0x0458  (6 bytes)
DATA_f_maletin:
	defb 001h,007h,002h	; 0452
	defb 0f8h,0f2h,004h	; 0455

; ----------------------------------------------------------------------
; DATOS f_pelota: Un sprite rojo
;   0x0458..0x045e  (6 bytes)
DATA_f_pelota:
	defb 001h,002h,001h	; 0458
	defb 0f7h,0f8h,008h	; 045b

; ----------------------------------------------------------------------
; DATOS f_carrito: Un sprite blanco
;   0x045e..0x0464  (6 bytes)
DATA_f_carrito:
	defb 001h,007h,002h	; 045e
	defb 0f9h,0f2h,00fh	; 0461

; ----------------------------------------------------------------------
; DATOS f_avioneta: Un sprite negro; mide 1 de medio ancho y 4 de medio alto
;   0x0464..0x046a  (6 bytes)
DATA_f_avioneta:
	defb 001h,001h,004h	; 0464
	defb 0f8h,0fah,001h	; 0467

; ----------------------------------------------------------------------
; DATOS f_escalera_der: Los 12 peldanos de la que sube a la derecha, contados
;   desde la casilla de su pie
;   0x046a..0x0485  (27 bytes)
DATA_f_escalera_der:
	defb 00ch,004h,004h	; 046a
	defw 00001h,00002h,00003h,0ffe3h,0ffe4h,0ffe5h,0ffc5h,0ffc6h,0ffc7h,0ffa7h,0ffa8h,0ffa9h	; 046d

; ----------------------------------------------------------------------
; DATOS f_escalera_izq: Y los de la que sube a la izquierda
;   0x0485..0x04a0  (27 bytes)
DATA_f_escalera_izq:
	defb 00ch,004h,004h	; 0485
	defw 0ffffh,0fffeh,0fffdh,0ffddh,0ffdch,0ffdbh,0ffbbh,0ffbah,0ffb9h,0ff99h,0ff98h,0ff97h	; 0488

; ----------------------------------------------------------------------
; DATOS f_radio: Cuatro caracteres, 2x2
;   0x04a0..0x04ab  (11 bytes)
DATA_f_radio:
	defb 004h,005h,002h	; 04a0
	defw 0ffdfh,0ffe0h,0ffffh,00000h	; 04a3  -> 0xffdf 0xffe0 0xffff DATA_cabecera

; ----------------------------------------------------------------------
; DATOS f_ascensor: Seis caracteres, 2x3
;   0x04ab..0x04ba  (15 bytes)
DATA_f_ascensor:
	defb 006h,0feh,000h	; 04ab
	defw 0ffdfh,0ffe0h,0ffffh,00000h,0001fh,00020h	; 04ae

; ----------------------------------------------------------------------
; DATOS m_quieto: Ningun paso
;   0x04ba..0x04bb  (1 bytes)
DATA_m_quieto:
	defb 000h	; 04ba

; ----------------------------------------------------------------------
; DATOS m_izq_2: Dos puntos por cuadro: Kelly, el ladron, el carrito y la
;   avioneta lentos
;   0x04bb..0x04be  (3 bytes)
DATA_m_izq_2:
	defb 001h	; 04bb
	defb 0feh,000h	; 04bc

; ----------------------------------------------------------------------
; DATOS m_der_2: Lo mismo hacia la derecha
;   0x04be..0x04c1  (3 bytes)
DATA_m_der_2:
	defb 001h	; 04be
	defb 002h,000h	; 04bf

; ----------------------------------------------------------------------
; DATOS m_izq_4: Cuatro puntos por cuadro
;   0x04c1..0x04c4  (3 bytes)
DATA_m_izq_4:
	defb 001h	; 04c1
	defb 0fch,000h	; 04c2

; ----------------------------------------------------------------------
; DATOS m_der_4: Cuatro puntos, a la derecha
;   0x04c4..0x04c7  (3 bytes)
DATA_m_der_4:
	defb 001h	; 04c4
	defb 004h,000h	; 04c5

; ----------------------------------------------------------------------
; DATOS m_izq_6: Seis puntos por cuadro
;   0x04c7..0x04ca  (3 bytes)
DATA_m_izq_6:
	defb 001h	; 04c7
	defb 0fah,000h	; 04c8

; ----------------------------------------------------------------------
; DATOS m_der_6: Seis puntos, a la derecha
;   0x04ca..0x04cd  (3 bytes)
DATA_m_der_6:
	defb 001h	; 04ca
	defb 006h,000h	; 04cb

; ----------------------------------------------------------------------
; DATOS m_izq_8: Ocho puntos por cuadro
;   0x04cd..0x04d0  (3 bytes)
DATA_m_izq_8:
	defb 001h	; 04cd
	defb 0f8h,000h	; 04ce

; ----------------------------------------------------------------------
; DATOS m_der_8: Ocho puntos, a la derecha
;   0x04d0..0x04d3  (3 bytes)
DATA_m_der_8:
	defb 001h	; 04d0
	defb 008h,000h	; 04d1

; ----------------------------------------------------------------------
; DATOS m_salto_quieto: 30 pasos (dx, dy): sube y baja en el sitio
;   0x04d3..0x0510  (61 bytes)
DATA_m_salto_quieto:
	defb 01eh	; 04d3
	defb 000h,000h,000h,0feh,000h,0feh,000h,0ffh,000h,0ffh	; 04d4  ..........
	defb 000h,0ffh,000h,000h,000h,0ffh,000h,000h,000h,000h	; 04de  ..........
	defb 000h,000h,000h,0ffh,000h,000h,000h,000h,000h,000h	; 04e8  ..........
	defb 000h,000h,000h,000h,000h,000h,000h,001h,000h,000h	; 04f2  ..........
	defb 000h,000h,000h,000h,000h,001h,000h,000h,000h,001h	; 04fc  ..........
	defb 000h,001h,000h,001h,000h,002h,000h,002h,000h,000h	; 0506  ..........

; ----------------------------------------------------------------------
; DATOS m_salto_izq: El mismo salto avanzando dos por cuadro
;   0x0510..0x054d  (61 bytes)
DATA_m_salto_izq:
	defb 01eh	; 0510
	defb 0feh,000h,0feh,0feh,0feh,0feh,0feh,0ffh,0feh,0ffh	; 0511  ..........
	defb 0feh,0ffh,0feh,000h,0feh,0ffh,0feh,000h,0feh,000h	; 051b  ..........
	defb 0feh,000h,0feh,0ffh,0feh,000h,0feh,000h,0feh,000h	; 0525  ..........
	defb 0feh,000h,0feh,000h,0feh,000h,0feh,001h,0feh,000h	; 052f  ..........
	defb 0feh,000h,0feh,000h,0feh,001h,0feh,000h,0feh,001h	; 0539  ..........
	defb 0feh,001h,0feh,001h,0feh,002h,0feh,002h,0feh,000h	; 0543  ..........

; ----------------------------------------------------------------------
; DATOS m_salto_der: El mismo, a la derecha
;   0x054d..0x058a  (61 bytes)
DATA_m_salto_der:
	defb 01eh	; 054d
	defb 002h,000h,002h,0feh,002h,0feh,002h,0ffh,002h,0ffh	; 054e  ..........
	defb 002h,0ffh,002h,000h,002h,0ffh,002h,000h,002h,000h	; 0558  ..........
	defb 002h,000h,002h,0ffh,002h,000h,002h,000h,002h,000h	; 0562  ..........
	defb 002h,000h,002h,000h,002h,000h,002h,001h,002h,000h	; 056c  ..........
	defb 002h,000h,002h,000h,002h,001h,002h,000h,002h,001h	; 0576  ..........
	defb 002h,001h,002h,001h,002h,002h,002h,002h,002h,000h	; 0580  ..........

; ----------------------------------------------------------------------
; DATOS m_sube_der: 34 pasos de la escalera: 32 puntos de alto y 68 de largo
;   0x058a..0x05cf  (69 bytes)
DATA_m_sube_der:
	defb 022h	; 058a
	defb 002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh	; 058b  ..........
	defb 002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh	; 0595  ..........
	defb 002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh	; 059f  ..........
	defb 002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh	; 05a9  ..........
	defb 002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh	; 05b3  ..........
	defb 002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh	; 05bd  ..........
	defb 002h,0ffh,002h,0ffh,002h,000h,002h,000h	; 05c7  ........

; ----------------------------------------------------------------------
; DATOS m_sube_izq: Los de la que sube a la izquierda
;   0x05cf..0x0614  (69 bytes)
DATA_m_sube_izq:
	defb 022h	; 05cf
	defb 0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh	; 05d0  ..........
	defb 0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh	; 05da  ..........
	defb 0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh	; 05e4  ..........
	defb 0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh	; 05ee  ..........
	defb 0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh	; 05f8  ..........
	defb 0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,0ffh	; 0602  ..........
	defb 0feh,0ffh,0feh,0ffh,0feh,000h,0feh,000h	; 060c  ........

; ----------------------------------------------------------------------
; DATOS m_pelota_a1_izq: Pelota de los niveles bajos, subiendo deprisa: uno de
;   alto cada dos cuadros
;   0x0614..0x0619  (5 bytes)
DATA_m_pelota_a1_izq:
	defb 002h	; 0614
	defb 0ffh,0ffh,0ffh,000h	; 0615

; ----------------------------------------------------------------------
; DATOS m_pelota_a2_izq: Subiendo despacio: uno cada seis
;   0x0619..0x0626  (13 bytes)
DATA_m_pelota_a2_izq:
	defb 006h	; 0619
	defb 0ffh,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 061a  ............

; ----------------------------------------------------------------------
; DATOS m_pelota_a3_izq: Bajando despacio
;   0x0626..0x0633  (13 bytes)
DATA_m_pelota_a3_izq:
	defb 006h	; 0626
	defb 0ffh,001h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 0627  ............

; ----------------------------------------------------------------------
; DATOS m_pelota_a4_izq: Bajando deprisa
;   0x0633..0x0638  (5 bytes)
DATA_m_pelota_a4_izq:
	defb 002h	; 0633
	defb 0ffh,001h,0ffh,000h	; 0634

; ----------------------------------------------------------------------
; DATOS m_pelota_a1_der: Los mismos cuatro hacia la derecha
;   0x0638..0x063d  (5 bytes)
DATA_m_pelota_a1_der:
	defb 002h	; 0638
	defb 001h,0ffh,001h,000h	; 0639

; ----------------------------------------------------------------------
; DATOS m_pelota_a2_der: Subiendo despacio
;   0x063d..0x064a  (13 bytes)
DATA_m_pelota_a2_der:
	defb 006h	; 063d
	defb 001h,0ffh,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h	; 063e  ............

; ----------------------------------------------------------------------
; DATOS m_pelota_a3_der: Bajando despacio
;   0x064a..0x0657  (13 bytes)
DATA_m_pelota_a3_der:
	defb 006h	; 064a
	defb 001h,001h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h	; 064b  ............

; ----------------------------------------------------------------------
; DATOS m_pelota_a4_der: Bajando deprisa
;   0x0657..0x065c  (5 bytes)
DATA_m_pelota_a4_der:
	defb 002h	; 0657
	defb 001h,001h,001h,000h	; 0658

; ----------------------------------------------------------------------
; DATOS m_pelota_b1_izq: Pelota de los niveles altos, subiendo deprisa: uno
;   por cuadro
;   0x065c..0x065f  (3 bytes)
DATA_m_pelota_b1_izq:
	defb 001h	; 065c
	defb 0ffh,0ffh	; 065d

; ----------------------------------------------------------------------
; DATOS m_pelota_b2_izq: Subiendo despacio: uno cada cuatro
;   0x065f..0x0668  (9 bytes)
DATA_m_pelota_b2_izq:
	defb 004h	; 065f
	defb 0ffh,0ffh,0ffh,000h,0ffh,000h,0ffh,000h	; 0660  ........

; ----------------------------------------------------------------------
; DATOS m_pelota_b3_izq: Bajando despacio
;   0x0668..0x0671  (9 bytes)
DATA_m_pelota_b3_izq:
	defb 004h	; 0668
	defb 0ffh,001h,0ffh,000h,0ffh,000h,0ffh,000h	; 0669  ........

; ----------------------------------------------------------------------
; DATOS m_pelota_b4_izq: Bajando deprisa
;   0x0671..0x0674  (3 bytes)
DATA_m_pelota_b4_izq:
	defb 001h	; 0671
	defb 0ffh,001h	; 0672

; ----------------------------------------------------------------------
; DATOS m_pelota_b1_der: Los mismos cuatro hacia la derecha
;   0x0674..0x0677  (3 bytes)
DATA_m_pelota_b1_der:
	defb 001h	; 0674
	defb 001h,0ffh	; 0675

; ----------------------------------------------------------------------
; DATOS m_pelota_b2_der: Subiendo despacio
;   0x0677..0x0680  (9 bytes)
DATA_m_pelota_b2_der:
	defb 004h	; 0677
	defb 001h,0ffh,001h,000h,001h,000h,001h,000h	; 0678  ........

; ----------------------------------------------------------------------
; DATOS m_pelota_b3_der: Bajando despacio
;   0x0680..0x0689  (9 bytes)
DATA_m_pelota_b3_der:
	defb 004h	; 0680
	defb 001h,001h,001h,000h,001h,000h,001h,000h	; 0681  ........

; ----------------------------------------------------------------------
; DATOS m_pelota_b4_der: Bajando deprisa
;   0x0689..0x068c  (3 bytes)
DATA_m_pelota_b4_der:
	defb 001h	; 0689
	defb 001h,001h	; 068a

; ----------------------------------------------------------------------
; DATOS t_movimientos: Los 32 movimientos: 0-7 Kelly y el ladron, 8 y 9 la
;   escalera, 10-15 carrito y avioneta, 16-31 pelotas
;   0x068c..0x06cc  (64 bytes)
DATA_t_movimientos:
	defw 004bah,004bah,004bbh,004beh,004d3h,004d3h,00510h,0054dh	; 068c
	defw 005cfh,0058ah,004c1h,004c4h,004c7h,004cah,004cdh,004d0h	; 069c
	defw 00614h,00638h,00619h,0063dh,00626h,0064ah,00633h,00657h	; 06ac
	defw 0065ch,00674h,0065fh,00677h,00668h,00680h,00671h,00689h	; 06bc

; ----------------------------------------------------------------------
; DATOS a_kelly: Posturas: 0 de pie, 2 andando (16 fotogramas de tres
;   dibujos), 4 y 6 saltando, 10 agachado
;   0x06cc..0x0712  (70 bytes)
DATA_a_kelly:
	defb 000h,001h,000h,004h,008h	; 06cc
	defb 002h,010h	; 06d1
	defb 020h,024h,028h,020h,024h,028h,020h,024h,028h,040h,044h,048h	; 06d3   $( $( $(@DH
	defb 040h,044h,048h,040h,044h,048h,040h,044h,048h,030h,034h,038h	; 06df  @DH@DH@DH048
	defb 030h,034h,038h,030h,034h,038h,050h,054h,058h,050h,054h,058h	; 06eb  048048PTXPTX
	defb 050h,054h,058h,050h,054h,058h,050h,054h,058h,050h,054h,058h	; 06f7  PTXPTXPTXPTX
	defb 004h,001h,050h,054h,058h	; 0703
	defb 006h,001h,050h,054h,058h	; 0708
	defb 010h,001h,010h,014h,018h	; 070d

; ----------------------------------------------------------------------
; DATOS a_ladron: 2 hacia la izquierda y 3 hacia la derecha, 8 fotogramas de 4
;   dibujos cada una
;   0x0712..0x0756  (68 bytes)
DATA_a_ladron:
	defb 002h,008h	; 0712
	defb 0b8h,0bch,0c0h,0c4h,0b8h,0bch,0c0h,0c4h,0b8h,0bch,0c8h,0cch,0b8h,0bch,0c8h,0cch	; 0714  ................
	defb 0b8h,0bch,0d0h,0d4h,0b8h,0bch,0d0h,0d4h,0b8h,0bch,0d8h,0dch,0b8h,0bch,0d8h,0dch	; 0724  ................
	defb 003h,008h,068h,06ch,070h,074h,068h,06ch,070h,074h,068h,06ch,078h,07ch,068h,06ch	; 0734  ..hlpthlpthlx|hl
	defb 078h,07ch,068h,06ch,080h,084h,068h,06ch,080h,084h,068h,06ch,088h,08ch,068h,06ch	; 0744  x|hl..hl..hl..hl
	defb 088h,08ch	; 0754

; ----------------------------------------------------------------------
; DATOS a_maletin: El dibujo EC
;   0x0756..0x0759  (3 bytes)
DATA_a_maletin:
	defb 000h,001h,0ech	; 0756

; ----------------------------------------------------------------------
; DATOS a_bolsa: El dibujo F0
;   0x0759..0x075c  (3 bytes)
DATA_a_bolsa:
	defb 000h,001h,0f0h	; 0759

; ----------------------------------------------------------------------
; DATOS a_pelota: Las dos posturas son la misma pelota
;   0x075c..0x0762  (6 bytes)
DATA_a_pelota:
	defb 000h,001h,0f4h	; 075c
	defb 001h,001h,0f4h	; 075f

; ----------------------------------------------------------------------
; DATOS a_carrito: Un dibujo para cada lado
;   0x0762..0x0768  (6 bytes)
DATA_a_carrito:
	defb 000h,001h,090h	; 0762
	defb 001h,001h,0e8h	; 0765

; ----------------------------------------------------------------------
; DATOS a_radio: Dos fotogramas; la postura 1 es la de la azotea, con los
;   caracteres morados
;   0x0768..0x077c  (20 bytes)
DATA_a_radio:
	defb 000h,002h	; 0768
	defb 0b8h,0b9h,0bah,0bbh	; 076a
	defb 0bch,0bdh,0bah,0bbh	; 076e
	defb 001h,002h	; 0772
	defb 058h,059h,05ah,05bh	; 0774
	defb 05ch,05dh,05ah,05bh	; 0778

; ----------------------------------------------------------------------
; DATOS a_avioneta: Dos fotogramas por lado: la helice
;   0x077c..0x0784  (8 bytes)
DATA_a_avioneta:
	defb 000h,002h,094h,098h	; 077c
	defb 001h,002h,0f8h,0ffh	; 0780

; ----------------------------------------------------------------------
; DATOS a_escalera_izq: Cuatro fotogramas de 12 peldanos
;   0x0784..0x07b6  (50 bytes)
DATA_a_escalera_izq:
	defb 000h,004h	; 0784
	defb 060h,0d0h,0d1h,060h,0d0h,0d1h,060h,0d0h,0d1h,060h,0d0h,0d1h	; 0786  `..`..`..`..
	defb 0d3h,0d2h,0d6h,0d3h,0d2h,0d6h,0d3h,0d2h,0d6h,0d3h,0d2h,0d6h	; 0792  ............
	defb 0dah,0d7h,0dbh,0dah,0d7h,0dbh,0dah,0d7h,0dbh,0dah,0d7h,0dbh	; 079e  ............
	defb 060h,0dch,061h,060h,0dch,061h,060h,0dch,061h,060h,0dch,061h	; 07aa  `.a`.a`.a`.a

; ----------------------------------------------------------------------
; DATOS a_escalera_der: Cuatro fotogramas de 12 peldanos
;   0x07b6..0x07e8  (50 bytes)
DATA_a_escalera_der:
	defb 000h,004h	; 07b6
	defb 068h,092h,091h,068h,092h,091h,068h,092h,091h,068h,092h,091h	; 07b8  h..h..h..h..
	defb 097h,098h,093h,097h,098h,093h,097h,098h,093h,097h,098h,093h	; 07c4  ............
	defb 09ah,09bh,099h,09ah,09bh,099h,09ah,09bh,099h,09ah,09bh,099h	; 07d0  ............
	defb 068h,09dh,09ch,068h,09dh,09ch,068h,09dh,09ch,068h,09dh,09ch	; 07dc  h..h..h..h..

; ----------------------------------------------------------------------
; DATOS a_ascensor: Postura 0 abriendose y 1 cerrandose: tres fotogramas de
;   seis caracteres
;   0x07e8..0x0810  (40 bytes)
DATA_a_ascensor:
	defb 000h,003h	; 07e8
	defb 0e0h,0e1h,0e0h,0e1h,0e2h,0e3h	; 07ea
	defb 0e4h,0e5h,0e4h,0e5h,0e6h,0e7h	; 07f0
	defb 084h,085h,084h,085h,086h,087h	; 07f6
	defb 001h,003h	; 07fc
	defb 0e4h,0e5h,0e4h,0e5h,0e6h,0e7h	; 07fe
	defb 0e0h,0e1h,0e0h,0e1h,0e2h,0e3h	; 0804
	defb 0c8h,0c9h,0c8h,0c9h,0cah,0cbh	; 080a

; ----------------------------------------------------------------------
; DATOS t_fotogramas: Los fotogramas de cada tipo, del 0 al 10
;   0x0810..0x0826  (22 bytes)
DATA_t_fotogramas:
	defw 006cch,00712h,0075ch,00768h,00762h,0077ch,00759h,00756h,00784h,007b6h,007e8h	; 0810

; ----------------------------------------------------------------------
; DATOS t_pantallas: Donde esta y cuanto ocupa comprimida cada una de las 8
;   pantallas; la 5 es la 1 y la 6 es la 2
;   0x0826..0x0846  (32 bytes)
DATA_t_pantallas:
	defw 02806h,0011ah	; 0826  -> DATA_z_pantalla_0 0x011a
	defw 0248fh,0010ch	; 082a  -> DATA_z_pantalla_1_5 0x010c
	defw 0239ah,000f5h	; 082e  -> DATA_z_pantalla_2_6 0x00f5
	defw 026bdh,00149h	; 0832  -> DATA_z_pantalla_3 0x0149
	defw 0259bh,00122h	; 0836  -> DATA_z_pantalla_4 0x0122
	defw 0248fh,0010ch	; 083a  -> DATA_z_pantalla_1_5 0x010c
	defw 0239ah,000f5h	; 083e  -> DATA_z_pantalla_2_6 0x00f5
	defw 02268h,00102h	; 0842  -> DATA_z_pantalla_7 0x0102

; ----------------------------------------------------------------------
; DATOS t_plano: Que clase de cosa hay en cada pantalla, de la planta baja a
;   la azotea: 1-4 estorbos, 7 y 8 escaleras
;   0x0846..0x0866  (32 bytes)
DATA_t_plano:
	defb 007h,003h,001h,003h,004h,003h,001h,000h	; 0846  ........
	defb 000h,004h,003h,004h,002h,004h,003h,008h	; 084e  ........
	defb 007h,002h,004h,003h,001h,002h,004h,000h	; 0856  ........
	defb 000h,002h,002h,003h,003h,002h,002h,000h	; 085e  ........

; ----------------------------------------------------------------------
; DATOS t_niveles: La plantilla que estrena cada nivel, del 1 al 16; cambia
;   por turno las clases 1, 2, 3 y 4
;   0x0866..0x0876  (16 bytes)
DATA_t_niveles:
	defb 014h,007h,00ch,00fh	; 0866
	defb 016h,009h,00eh,010h	; 086a
	defb 013h,008h,00bh,011h	; 086e
	defb 015h,008h,00bh,012h	; 0872

; ----------------------------------------------------------------------
; DATOS t_radar: Tres sprites sin colocar: dibujo E0 negro, E0 blanco y E4
;   magenta
;   0x0876..0x0882  (12 bytes)
DATA_t_radar:
	defb 0e0h,0e0h,0e0h,001h	; 0876
	defb 0e0h,0e0h,0e0h,00fh	; 087a
	defb 0e0h,0e0h,0e4h,00dh	; 087e

; ----------------------------------------------------------------------
; DATOS iniciales: "JRA,PCK,JGH": tres grupos de iniciales que no lee ninguna
;   instruccion
;   0x0882..0x088d  (11 bytes)
DATA_iniciales:
	defb 04ah,052h,041h,02ch,050h,043h,04bh,02ch,04ah,047h,048h	; 0882  JRA,PCK,JGH

; ----------------------------------------------------------------------
; DATOS t_rayas: Las cuatro rayas de color del rotulo de Activision: Y, X,
;   dibujo y color
;   0x088d..0x089d  (16 bytes)
DATA_t_rayas:
	defb 0b7h,06dh,0b0h,008h	; 088d
	defb 0b7h,06dh,0b4h,00bh	; 0891
	defb 0b7h,06dh,060h,00ah	; 0895
	defb 0b7h,06dh,064h,003h	; 0899

; ----------------------------------------------------------------------
; DATOS t_suelo_0: Los dos sprites que completan el suelo junto a las
;   escaleras de la pantalla 0
;   0x089d..0x08a5  (8 bytes)
DATA_t_suelo_0:
	defb 037h,080h,0a4h,00ah	; 089d
	defb 077h,080h,0a4h,00ah	; 08a1

; ----------------------------------------------------------------------
; DATOS t_suelo_7: Y el de la pantalla 7
;   0x08a5..0x08a9  (4 bytes)
DATA_t_suelo_7:
	defb 057h,070h,0ach,00ah	; 08a5

; ----------------------------------------------------------------------
; DATOS t_rotulo: Los siete caracteres del rotulo de Activision
;   0x08a9..0x08b0  (7 bytes)
DATA_t_rotulo:
	defb 050h,051h,070h,071h,072h,073h,074h	; 08a9

; ----------------------------------------------------------------------
; DATOS t_copyright: Los siete de "Copr. 1983,1984"
;   0x08b0..0x08b7  (7 bytes)
DATA_t_copyright:
	defb 075h,076h,077h,078h,079h,07ah,07bh	; 08b0

; ----------------------------------------------------------------------
; DATOS n_ram: Cuanta RAM se borra: 0x0193
;   0x08b7..0x08b9  (2 bytes)
DATA_n_ram:
	defw 00193h	; 08b7

; ======================================================================
; CODIGO 0x08b9..0x09f3  (314 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ESPERAR UN CUADRO =====
; ----------------------------------------------------------------------
espera_cuadros:		; B cuadros: en cada uno suena la musica, se lee el mando y se vuelcan los sprites
	push ix		;08b9   ; IX e IY son de quien llama
	push iy		;08bb
L_08BD:
	push bc			;08bd   ; cuantos quedan
	call nada		;08be   ; un `ret` suelto
	call toca_sonido		;08c1   ; la musica y los efectos
	call lee_mando		;08c4   ; el mando y el teclado
	call teclas_de_control		;08c7   ; ESC (pausa) y STOP (reiniciar)
	ld b,007h		;08ca   ; registro 7
	ld c,001h		;08cc   ; borde negro; se escribe antes y despues de esperar, siempre con el mismo valor
	call pon_registro		;08ce
L_08D1:
	ei			;08d1   ; abre las interrupciones
	ld a,(0e00ch)		;08d2   ; el aviso que pone 0x0154
	or a			;08d5   ; espera
	jr z,L_08D1		;08d6   ; da vueltas aqui lo que sobra del cuadro
	xor a			;08d8
	ld (0e00ch),a		;08d9   ; borra el aviso
	ld b,007h		;08dc
	ld c,001h		;08de
	call pon_registro		;08e0
	ld bc,00080h		;08e3   ; los 32 sprites
	ld de,01b00h		;08e6   ; a su tabla
	ld hl,0e0e4h		;08e9   ; desde la copia en RAM
	call copia_a_vram		;08ec
	pop bc			;08ef
	djnz L_08BD		;08f0   ; otro cuadro
	pop iy		;08f2
	pop ix		;08f4
	ret			;08f6

; ----------------------------------------------------------------------
; ===== CAMBIAR DE PANTALLA =====
; ----------------------------------------------------------------------
pinta_pantalla:		; La pantalla nueva entera: edificio, estorbos, ascensor y radar; y coloca al ladron si esta en ella
	ld ix,0e040h		;08f7   ; del ladron en adelante
	ld b,00dh		;08fb   ; trece objetos: el ladron y los doce estorbos
L_08FD:
	push bc			;08fd
	bit 7,(ix+000h)		;08fe   ; solo los de sprites
	call nz,esconde_objeto		;0902   ; los esconde
	ld bc,0000bh		;0905   ; al siguiente
	add ix,bc		;0908
	pop bc			;090a
	djnz L_08FD		;090b
	ld a,0e0h		;090d   ; Y = E0: debajo de la pantalla
	ld de,00010h		;090f   ; los cuatro ultimos sprites
	ld hl,01b70h		;0912   ; el 28 en adelante, que rematan el suelo junto a las escaleras
	call rellena_vram		;0915
	call coloca_estorbos		;0918   ; los estorbos de esta pantalla
	ld hl,01840h		;091b   ; las filas 0 y 1 son del marcador: el edificio empieza en la 2
	ld (0e1c4h),hl		;091e
	call descomprime_pantalla		;0921   ; y se descomprime
	ld a,(0e166h)		;0924   ; ya es la pantalla que se ve
	ld (0e167h),a		;0927
	call pinta_radar		;092a   ; el radar
	ld a,(0e167h)		;092d
	cp 003h		;0930   ; en la del ascensor
	jr nz,L_0945		;0932
	ld a,(0e1c3h)		;0934   ; si no va viajando
	cp 001h		;0937   ; 1: viajando, no hay puerta que pintar
	jr z,L_0945		;0939
	ld ix,0e0cfh		;093b   ; el objeto del ascensor
	call dibuja_objeto		;093f   ; dibuja la puerta
	ld (ix+009h),c		;0942   ; y no pasa de fotograma: C era el que habia
L_0945:
	ld a,(0e167h)		;0945   ; trampa contra las copias en RAM: solo en la pantalla 4
	cp 004h		;0948   ; la 4
	jr nz,L_095A		;094a
	ld hl,DATA_marca_de_copia		;094c   ; 0x09F3 vale 4A en el cartucho; en RAM, 0x0AD1 lo ha puesto a cero
	ld a,(hl)			;094f
	or a			;0950
	jr nz,L_095A		;0951   ; es el cartucho: sigue
	ld a,r		;0953   ; R, el contador de refresco: un numero cualquiera
	ld h,a			;0955
	ld a,r		;0956   ; y otro para la parte baja
	ld l,a			;0958
	jp (hl)			;0959   ; en una copia, salta a una direccion al azar
L_095A:
	ld a,(0e167h)		;095a   ; en la pantalla 0, dos escaleras mecanicas
	or a			;095d
	jr nz,L_096D		;095e
	ld hl,DATA_t_suelo_0		;0960   ; dos sprites completan el borde del suelo al que suben
	ld de,0e154h		;0963   ; los sprites 28 y 29
	ld bc,00008h		;0966
	ldir		;0969
	jr L_097C		;096b
L_096D:
	cp 007h		;096d
	jr nz,L_097C		;096f
	ld hl,DATA_t_suelo_7		;0971   ; en la 7, una sola
	ld de,0e154h		;0974   ; solo el 28
	ld bc,00004h		;0977
	ldir		;097a
L_097C:
	ld a,(0e168h)		;097c   ; ha entrado en la pantalla del ladron?
	ld c,a			;097f
	ld a,(0e167h)		;0980   ; la de Kelly y la del ladron
	cp c			;0983
	jr z,L_0987		;0984   ; es la misma
	ret			;0986
L_0987:
	or a			;0987   ; solo en las de los extremos
	jr z,L_098F		;0988
	cp 007h		;098a
	jr z,L_098F		;098c   ; la 0 y la 7 son las que tienen escalera
	ret			;098e
L_098F:
	ld a,(0e172h)		;098f   ; la planta de Kelly
	cp 003h		;0992   ; en la azotea, nada
	ret z			;0994
	ld iy,0e035h		;0995   ; Kelly
	xor (iy+001h)		;0999   ; hacia donde mira, contra la planta
	bit 0,a		;099c   ; solo si va hacia el final por el que se sube
	ret nz			;099e   ; va al contrario: no se toca al ladron
	ld ix,0e040h		;099f   ; el ladron
	ld hl,0e171h		;09a3   ; la planta del ladron
	ld a,(0e172h)		;09a6
	cp (hl)			;09a9
	jr nz,L_09B9		;09aa   ; estan en la misma planta
	ld a,(0e039h)		;09ac   ; la X con la que entra Kelly, 0F o F1
	neg		;09af   ; la contraria
	sra a		;09b1   ; a la mitad: F8 o 07, pegado al otro borde
	ld (0e044h),a		;09b3   ; el ladron aparece alli
	call borde_del_ladron		;09b6   ; y cambia de planta en el acto
L_09B9:
	ld hl,0e171h		;09b9   ; si ahora esta justo en la de encima...
	ld a,(0e172h)		;09bc   ; la planta de Kelly mas una
	inc a			;09bf
	cp (hl)			;09c0
	jr nz,L_09D4		;09c1   ; no: se queda donde estaba
	ld a,(0e044h)		;09c3   ; su X
	bit 0,(hl)		;09c6   ; medida desde el lado de la escalera
	jr nz,L_09CC		;09c8
	neg		;09ca   ; en las pares la escalera esta a la izquierda
L_09CC:
	cp 080h		;09cc   ; ya le saca media pantalla?
	jr nc,L_09D4		;09ce   ; le saca bastante
	ld (ix+004h),080h		;09d0   ; si no, se la dan: X = 80
L_09D4:
	ret			;09d4
descomprime_pantalla:		; El edificio: 17 filas de 32 caracteres
	ld a,(0e166h)		;09d5   ; la pantalla de Kelly
	ld c,a			;09d8
	ld b,000h		;09d9
	ld hl,DATA_t_pantallas		;09db   ; cuatro bytes por pantalla
	add hl,bc			;09de
	add hl,bc			;09df
	add hl,bc			;09e0
	add hl,bc			;09e1   ; donde empieza
	ld e,(hl)			;09e2
	inc hl			;09e3
	ld d,(hl)			;09e4
	inc hl			;09e5   ; cuanto ocupa
	ld c,(hl)			;09e6
	inc hl			;09e7
	ld b,(hl)			;09e8
	ld ix,(0e1c4h)		;09e9   ; destino, la fila 2
	ld h,b			;09ed
	ld l,c			;09ee
	call descomprime		;09ef
	ret			;09f2

; ----------------------------------------------------------------------
; DATOS marca_de_copia: "JA": 0x094C mira el primer byte; si es cero, es que
;   el programa esta en RAM
;   0x09f3..0x09f5  (2 bytes)
DATA_marca_de_copia:
	defb 04ah,041h	; 09f3

; ======================================================================
; CODIGO 0x09f5..0x107a  (1669 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PREPARAR LA PARTIDA =====
; ----------------------------------------------------------------------
carga_partida:		; Dibujos, colores, sprites, marcador y ascensor
	ld b,007h		;09f5
	ld c,0f1h		;09f7   ; borde negro
	call pon_registro		;09f9
	ld ix,00000h		;09fc   ; dibujos de los primeros caracteres
	ld de,DATA_z_caracteres_1		;0a00
	ld hl,00051h		;0a03   ; lo que ocupa comprimido
	call descomprime		;0a06
	ld ix,001f8h		;0a09   ; y del 3F en adelante
	ld de,DATA_z_caracteres_2		;0a0d
	ld hl,002cch		;0a10   ; lo que ocupa comprimido
	call descomprime		;0a13
	ld bc,00020h		;0a16   ; los 32 colores
	ld de,02000h		;0a19   ; la tabla de colores
	ld hl,DATA_t_colores		;0a1c
	call copia_a_vram		;0a1f
	ld ix,01800h		;0a22   ; la pantalla entera, con el radar y el pie, que ya no se tocan
	ld de,DATA_z_marcador		;0a26
	ld hl,0013dh		;0a29   ; lo que ocupa comprimido
	call descomprime		;0a2c
	ld a,0e0h		;0a2f   ; Y = E0
	ld de,00100h		;0a31   ; 256 bytes: tapa tambien lo que hay detras de los 32 sprites
	ld hl,01b00h		;0a34   ; todos los sprites, escondidos
	call rellena_vram		;0a37
	ld hl,DATA_t_rayas		;0a3a   ; cuatro sprites: las rayas de color del rotulo de Activision
	ld de,0e134h		;0a3d   ; los sprites 20 a 23
	ld bc,00010h		;0a40   ; cuatro sprites
	ldir		;0a43
	ld hl,DATA_t_radar		;0a45   ; los tres puntos del radar
	ld de,0e144h		;0a48   ; los sprites 24 a 26
	ld bc,0000ch		;0a4b   ; tres sprites
	ldir		;0a4e
	ld ix,03b00h		;0a50   ; los dibujos comunes, detras de los de Kelly mirando a la izquierda
	ld de,DATA_z_sprites		;0a54
	ld hl,00338h		;0a57
	call descomprime		;0a5a
	ld ix,03800h		;0a5d   ; Kelly mirando a la izquierda
	ld de,DATA_z_kelly_izq		;0a61
	ld hl,00171h		;0a64
	call descomprime		;0a67
	ld b,006h		;0a6a   ; registro 6
	ld c,006h		;0a6c   ; usa los de 0x3000 mientras tanto
	call pon_registro		;0a6e
	ld ix,03300h		;0a71   ; los comunes, otra vez, detras de los de Kelly mirando a la derecha
	ld de,DATA_z_sprites		;0a75
	ld hl,00338h		;0a78
	call descomprime		;0a7b
	ld ix,03000h		;0a7e   ; Kelly mirando a la derecha
	ld de,DATA_z_kelly_der		;0a82
	ld hl,00173h		;0a85
	call descomprime		;0a88
	call marcador_nuevo		;0a8b   ; vidas, puntos y tiempo
	ld b,001h		;0a8e   ; registro 1
	ld c,0e2h		;0a90   ; enciende la pantalla
	call pon_registro		;0a92
	ld a,09bh		;0a95   ; 0x9B y 0 en E000 y E001, que nadie lee
	ld b,a			;0a97
	xor a			;0a98
	ld hl,0e000h		;0a99
	ld (hl),b			;0a9c
	inc hl			;0a9d
	ld (hl),a			;0a9e
	ld hl,03000h		;0a9f   ; 0x3000 en E1C7, que nadie lee
	ld (0e1c7h),hl		;0aa2
	ld a,075h		;0aa5   ; la semilla del azar es siempre la misma
	ld (0e174h),a		;0aa7   ; el reparto del botin se repite en cada partida
	call sin_estorbos		;0aaa   ; ningun estorbo
	ld bc,00017h		;0aad   ; plantilla 23: el ascensor
	ld de,0e0cfh		;0ab0   ; en su sitio de la RAM
	call crea_objeto		;0ab3
	ld a,003h		;0ab6   ; empieza abierto
	ld (0e1c3h),a		;0ab8   ; estado 3
	ld a,001h		;0abb   ; en la primera planta
	ld (0e173h),a		;0abd
	ld a,078h		;0ac0   ; 120 cuadros
	ld (0e1c2h),a		;0ac2
	ld a,0ffh		;0ac5   ; empieza esperando
	ld (0e178h),a		;0ac7   ; 0x01E4 la va descontando
	ld a,000h		;0aca   ; juega el jugador
	ld (0e179h),a		;0acc
	ld a,000h		;0acf   ; primera marca contra las copias: un 0 en 0x09F3...
	ld (DATA_marca_de_copia),a		;0ad1
	ld a,000h		;0ad4   ; ...y otro en 0x0AE2, encima del programa
	ld (00ae2h),a		;0ad6   ; aqui habia un `ld hl,`
	ld a,(00ae2h)		;0ad9   ; en el cartucho sigue habiendo un 21
	or a			;0adc   ; sigue siendo el programa?
	jr nz,L_0AE1		;0add   ; es ROM: adelante
L_0ADF:
	jr L_0ADF		;0adf   ; es RAM: se queda aqui para siempre
L_0AE1:
	ret			;0ae1
sin_estorbos:		; Las cuatro clases de estorbo, vacias; el botin y las escaleras, en su sitio
	ld hl,0e19fh		;0ae2   ; la clase 0 y las 1 a 4
	ld de,0e1a0h		;0ae5
	ld bc,00004h		;0ae8
	ld (hl),002h		;0aeb   ; plantilla 2: nada
	ldir		;0aed
	ex de,hl			;0aef
	ld (hl),004h		;0af0   ; clase 5: plantilla 4, el maletin
	inc hl			;0af2
	ld (hl),003h		;0af3   ; clase 6: plantilla 3, la bolsa
	inc hl			;0af5
	ld (hl),005h		;0af6   ; clase 7: plantilla 5, la escalera que sube a la izquierda
	inc hl			;0af8
	ld (hl),006h		;0af9   ; clase 8: plantilla 6, la que sube a la derecha
	ret			;0afb
coloca_intento:		; Coloca a todos y reparte el botin y el estorbo nuevo del nivel
	ld a,(0e179h)		;0afc   ; FF: la lleva el juego
	or a			;0aff
	jr nz,L_0B14		;0b00   ; en demostracion
	ld a,0ffh		;0b02   ; a esperar
	ld (0e178h),a		;0b04
	ld hl,00078h		;0b07   ; 120 cuadros
	ld (0e17bh),hl		;0b0a
	ld a,000h		;0b0d   ; numero de demostracion
	ld (0e1c9h),a		;0b0f
	jr L_0B3D		;0b12   ; el nivel no cambia: lo cambia 0x11D2
L_0B14:
	ld a,(0e1c9h)		;0b14   ; la siguiente demostracion
	inc a			;0b17
	ld (0e1c9h),a		;0b18   ; numero de demostracion
	and 00fh		;0b1b   ; ensenan los niveles en orden: el 2, el 3... el 16 y el 1
	ld (0e16ah),a		;0b1d   ; nivel de la demostracion
	call z,sin_estorbos		;0b20   ; y vuelta a empezar
	ld a,(0e1c9h)		;0b23
	cp 05ah		;0b26   ; mas de 90 demostraciones (5A)
	jr c,L_0B3D		;0b28   ; aun no
	jr z,L_0B3D		;0b2a
	ld b,001h		;0b2c   ; registro 1
	ld c,0a2h		;0b2e   ; apaga la pantalla
	call pon_registro		;0b30
L_0B33:
	ld b,001h		;0b33   ; un cuadro
	call espera_cuadros		;0b35
	call mira_return		;0b38   ; solo RETURN la despierta
	jr L_0B33		;0b3b   ; y si no, se queda asi
L_0B3D:
	call tiempo_nuevo		;0b3d   ; tiempo a 50 y marcador
	ld bc,00000h		;0b40   ; plantilla 0
	ld de,0e035h		;0b43   ; Kelly
	call crea_objeto		;0b46
	ld a,010h		;0b49   ; sus tres sprites, desde el 16
	ld (0e03dh),a		;0b4b   ; casilla +8 de Kelly
	ld a,000h		;0b4e   ; en la planta baja
	ld (0e172h),a		;0b50
	ld b,006h		;0b53   ; registro 6
	ld c,007h		;0b55   ; mirando a la izquierda
	call pon_registro		;0b57
	ld bc,00001h		;0b5a   ; plantilla 1
	ld de,0e040h		;0b5d   ; el ladron
	call crea_objeto		;0b60
	ld a,000h		;0b63   ; sus cuatro sprites, desde el 0: por delante de todos
	ld (0e048h),a		;0b65   ; casilla +8 del ladron
	ld a,001h		;0b68   ; en la primera planta
	ld (0e171h),a		;0b6a
	ld a,007h		;0b6d   ; Kelly, en la ultima pantalla
	ld (0e166h),a		;0b6f
	ld a,003h		;0b72   ; el ladron, en la del ascensor
	ld (0e168h),a		;0b74
	ld hl,DATA_t_plano		;0b77   ; el plano de los estorbos
	ld de,0e17fh		;0b7a   ; a RAM, que el botin lo cambia
	ld bc,00020h		;0b7d   ; 4 plantas por 8 pantallas
	ldir		;0b80
	ld ix,0e17fh		;0b82   ; la fila de la planta baja
	ld b,004h		;0b86   ; un premio por planta
L_0B88:
	call azar		;0b88   ; un numero al azar
	inc a			;0b8b
	and 007h		;0b8c   ; de 0 a 7
	jr z,L_0B88		;0b8e   ; ni la 0
	cp 003h		;0b90   ; ni la del ascensor
	jr z,L_0B88		;0b92   ; otro numero
	cp 007h		;0b94   ; ni la 7
	jr nc,L_0B88		;0b96   ; otro numero
	ld e,a			;0b98
	ld d,000h		;0b99
	push ix		;0b9b
	pop hl			;0b9d
	add hl,de			;0b9e   ; la pantalla que ha salido
	bit 0,b		;0b9f   ; una planta si y otra no
	jr z,L_0BA7		;0ba1
	ld (hl),006h		;0ba3   ; bolsa en la primera y en la azotea
	jr L_0BA9		;0ba5
L_0BA7:
	ld (hl),005h		;0ba7   ; maletin en la baja y en la segunda
L_0BA9:
	ld de,00008h		;0ba9   ; la planta siguiente
	add ix,de		;0bac   ; ocho pantallas por fila
	djnz L_0B88		;0bae
	ld a,(0e16ah)		;0bb0   ; el nivel
	cp 010h		;0bb3   ; 16 niveles distintos
	jr nc,L_0BCA		;0bb5   ; del 17 en adelante todo se queda como en el 16
	ld e,a			;0bb7
	ld d,000h		;0bb8
	ld hl,DATA_t_niveles		;0bba   ; que plantilla se estrena
	add hl,de			;0bbd
	ex de,hl			;0bbe
	and 003h		;0bbf   ; cada nivel cambia una de las cuatro clases
	ld c,a			;0bc1
	ld b,000h		;0bc2
	ld hl,0e1a0h		;0bc4   ; la clase 1 en el nivel 1, la 2 en el 2...
	add hl,bc			;0bc7
	ld a,(de)			;0bc8   ; la estrena
	ld (hl),a			;0bc9   ; las otras tres se quedan como estaban
L_0BCA:
	ret			;0bca
azar:		; Registro de 8 bits con realimentacion: 217 numeros y se repite
	ld hl,0e174h		;0bcb   ; la semilla
	ld a,(hl)			;0bce
	sla a		;0bcf   ; por ocho
	sla a		;0bd1
	sla a		;0bd3
	xor (hl)			;0bd5   ; mezclado con el mismo
	sla a		;0bd6   ; el bit de arriba, al acarreo
	rl (hl)		;0bd8   ; entra por abajo
	ld a,(hl)			;0bda   ; el numero nuevo
	ret			;0bdb
coloca_estorbos:		; Los estorbos de la pantalla en la que entra Kelly, planta por planta
	ld hl,0e17fh		;0bdc
	ld a,(0e166h)		;0bdf   ; la columna del plano
	ld e,a			;0be2
	ld d,000h		;0be3
	add hl,de			;0be5
	ld (0e16bh),hl		;0be6   ; por donde va en el plano
	ld iy,0e035h		;0be9   ; Kelly
	ld ix,0e04bh		;0bed   ; el primer hueco para estorbos
	ld a,000h		;0bf1
	ld (0e170h),a		;0bf3   ; planta baja
L_0BF6:
	ld e,(hl)			;0bf6   ; la clase que toca aqui
	ld a,e			;0bf7
	cp 007h		;0bf8   ; las escaleras siempre estan
	jr z,L_0C20		;0bfa   ; la que sube a la izquierda
	cp 008h		;0bfc
	jr z,L_0C20		;0bfe   ; la que sube a la derecha
	ld a,(0e168h)		;0c00   ; el ladron, en esta pantalla?
	ld c,a			;0c03
	ld a,(0e166h)		;0c04
	cp c			;0c07
	jr nz,L_0C20		;0c08   ; no: el estorbo de siempre
	ld a,(0e171h)		;0c0a   ; en esta planta?
	ld c,a			;0c0d
	ld a,(0e170h)		;0c0e
	cp c			;0c11
	jr nz,L_0C20		;0c12   ; no: el estorbo de siempre
	ld a,(0e172h)		;0c14   ; y Kelly tambien?
	ld c,a			;0c17
	ld a,(0e170h)		;0c18
	cp c			;0c1b
	jr nz,L_0C20		;0c1c   ; no: el estorbo de siempre
	ld e,000h		;0c1e   ; entonces no hay estorbo ni botin: queda el camino libre entre los dos
L_0C20:
	ld d,000h		;0c20
	ld hl,0e19fh		;0c22   ; la plantilla de esa clase en este nivel
	add hl,de			;0c25
	ld c,(hl)			;0c26
	ld b,000h		;0c27
	ld (0e0dch),bc		;0c29   ; guardada
	ld b,003h		;0c2d   ; tres objetos por planta
L_0C2F:
	push bc			;0c2f
	push ix		;0c30
	pop de			;0c32
	ld bc,(0e0dch)		;0c33   ; la plantilla
	call crea_objeto		;0c37   ; lo crea
	ld a,(0e170h)		;0c3a
	ld e,a			;0c3d   ; dos sprites por planta
	sla e		;0c3e
	ld a,004h		;0c40   ; el primero de los estorbos es el sprite 5
	add a,e			;0c42
	pop bc			;0c43
	push bc			;0c44
	add a,b			;0c45   ; y cada hueco, uno mas
	ld (ix+008h),a		;0c46   ; su primer sprite
	sla e		;0c49   ; cuatro por planta
	ld a,00ch		;0c4b
	sub e			;0c4d   ; menos cuanto mas arriba
	sla a		;0c4e   ; por ocho puntos: 32 por planta
	sla a		;0c50
	sla a		;0c52
	add a,032h		;0c54   ; la altura de la planta baja
	add a,(ix+005h)		;0c56   ; mas lo que diga su plantilla
	ld (ix+005h),a		;0c59
	ld a,(ix+000h)		;0c5c   ; el tipo, sin el bit de los sprites
	and 03fh		;0c5f   ; fuera el bit 7
	cp 003h		;0c61   ; la radio
	jr nz,L_0C72		;0c63
	ld a,(0e170h)		;0c65   ; en la azotea
	cp 003h		;0c68
	jr nz,L_0C70		;0c6a
	ld (ix+006h),001h		;0c6c   ; es de otro color: postura 1
L_0C70:
	jr L_0C8C		;0c70
L_0C72:
	cp 006h		;0c72   ; maletines, bolsas, escaleras y ascensor no se mueven
	jr nc,L_0C8C		;0c74   ; del 6 en adelante
	bit 0,(iy+001h)		;0c76   ; hacia donde mira Kelly
	jr nz,L_0C8C		;0c7a   ; mira a la derecha: como viene en la plantilla
	set 0,(ix+007h)		;0c7c   ; mira a la izquierda: el estorbo va hacia la derecha
	set 0,(ix+006h)		;0c80   ; y es el otro dibujo
	ld a,(ix+004h)		;0c84   ; la X...
	neg		;0c87   ; y sale del lado contrario: siempre de frente
	ld (ix+004h),a		;0c89   ; ...cambiada de signo
L_0C8C:
	ld hl,0e0dch		;0c8c
	bit 4,(ix+001h)		;0c8f   ; bit 4: detras viene otro
	jr nz,L_0C99		;0c93
	ld (hl),002h		;0c95   ; no: los que quedan, vacios
	jr L_0C9A		;0c97
L_0C99:
	inc (hl)			;0c99   ; si: la plantilla siguiente
L_0C9A:
	ld de,0000bh		;0c9a   ; al hueco siguiente
	add ix,de		;0c9d
	pop bc			;0c9f
	djnz L_0C2F		;0ca0   ; los tres huecos
	ld de,00008h		;0ca2   ; la planta de arriba, en el plano
	ld hl,(0e16bh)		;0ca5
	add hl,de			;0ca8
	ld (0e16bh),hl		;0ca9   ; la fila de arriba, misma columna
	ld a,(0e170h)		;0cac
	inc a			;0caf
	ld (0e170h),a		;0cb0
	cp 004h		;0cb3   ; las cuatro
	jp nz,L_0BF6		;0cb5
	ld a,014h		;0cb8   ; cuadros hasta el primer cambio de las pelotas
	ld (0e17dh),a		;0cba   ; 20
	ret			;0cbd

; ----------------------------------------------------------------------
; ===== KELLY =====
; Estado (E036): bit 0 mira a la derecha, 1 anda, 2 salta, 3 escalera mecanica, 4 agachado, 5 dentro del ascensor,
; 6 demostracion, 7 no hace caso del mando. Los bits 0 a 2 son tambien el numero de movimiento.
; ----------------------------------------------------------------------
mueve_kelly:		; Un cuadro de Kelly
	ld ix,0e035h		;0cbe   ; el objeto de Kelly
	ld a,(ix+001h)		;0cc2
	bit 7,a		;0cc5   ; saltando, en la escalera o viajando en el ascensor
	jp nz,kelly_a_su_aire		;0cc7   ; bit 7: a su aire
	and 001h		;0cca   ; D = estado nuevo, de momento solo hacia donde mira
	ld d,a			;0ccc   ; en D se va montando el estado nuevo
	ld a,(0e003h)		;0ccd   ; el mando
	and 004h		;0cd0   ; abajo?
	jr z,L_0D18		;0cd2   ; no: otra cosa
	ld a,000h		;0cd4   ; se acaba la espera del principio
	ld (0e178h),a		;0cd6
	bit 5,(ix+001h)		;0cd9   ; dentro del ascensor?
	jr z,L_0CEA		;0cdd
	ld (ix+001h),d		;0cdf   ; sale
	ld a,(ix+005h)		;0ce2   ; dos puntos mas abajo, delante de la puerta
	add a,002h		;0ce5
	ld (ix+005h),a		;0ce7   ; baja a la linea del suelo
L_0CEA:
	bit 4,(ix+001h)		;0cea   ; ya estaba agachado?
	jr nz,L_0D15		;0cee   ; si, no hay nada que hacer
	ld (ix+007h),d		;0cf0   ; quieto
	set 4,d		;0cf3   ; bit 4: agachado
	ld (ix+001h),d		;0cf5   ; y deja de andar
	res 0,d		;0cf8
	ld (ix+006h),d		;0cfa   ; postura 10
	ld hl,DATA_f_kelly_agachado		;0cfd   ; la forma mas estrecha
	ld (0e037h),hl		;0d00   ; casillas +2 y +3 de Kelly
	ld a,(ix+005h)		;0d03   ; dos puntos hacia abajo: por ellos no le da la avioneta
	add a,002h		;0d06
	ld (ix+005h),a		;0d08   ; su Y
	xor a			;0d0b
	ld (ix+00ah),a		;0d0c   ; desde el primer paso
	ld (ix+009h),a		;0d0f
	call dibuja_objeto		;0d12   ; lo dibuja
L_0D15:
	ret			;0d15

; ----------------------------------------------------------------------
; Nadie llega a este salto: detras de un `ret` y sin nada que lo nombre.
; ----------------------------------------------------------------------
L_0D16:
	jr L_0D3E		;0d16   ; sin uso
L_0D18:
	ld a,(ix+006h)		;0d18   ; la postura
	bit 4,a		;0d1b   ; estaba agachado?
	jr z,L_0D3E		;0d1d   ; no: de pie
	ld (ix+001h),d		;0d1f   ; se levanta
	ld (ix+007h),d		;0d22   ; y sin andar
	res 0,d		;0d25
	ld (ix+006h),d		;0d27   ; postura de pie
	ld d,(ix+001h)		;0d2a
	ld bc,DATA_f_kelly		;0d2d   ; la forma de siempre
	ld (ix+002h),c		;0d30   ; casillas +2 y +3
	ld (ix+003h),b		;0d33
	ld a,(ix+005h)		;0d36   ; los dos puntos, otra vez
	sub 002h		;0d39
	ld (ix+005h),a		;0d3b
L_0D3E:
	bit 5,(ix+001h)		;0d3e   ; en el ascensor solo sirve abajo
	ret nz			;0d42   ; sigue dentro
	ld a,(0e003h)		;0d43   ; solo arriba, sin diagonal
	cp 001h		;0d46
	jr nz,L_0D8A		;0d48   ; no: andar o saltar
	ld a,000h		;0d4a   ; se acaba la espera
	ld (0e178h),a		;0d4c
	ld a,(0e167h)		;0d4f   ; en la pantalla del ascensor
	cp 003h		;0d52
	jr nz,L_0D8A		;0d54   ; no hay ascensor
	ld a,(0e0d0h)		;0d56   ; abierto?
	bit 0,a		;0d59
	jr z,L_0D8A		;0d5b   ; cerrado
	ld iy,0e0cfh		;0d5d   ; el ascensor
	call suma_medidas		;0d61   ; lo que miden los dos
	call se_tocan		;0d64   ; se tocan?
	jr c,L_0D8A		;0d67   ; no llega a la puerta
	xor a			;0d69
	ld (ix+007h),a		;0d6a   ; quieto
	ld (ix+006h),a		;0d6d
	ld (ix+009h),a		;0d70
	ld (ix+00ah),a		;0d73
	set 5,d		;0d76   ; bit 5: dentro
	ld (ix+001h),d		;0d78   ; andar y saltar quedan fuera
	ld a,(ix+005h)		;0d7b   ; dos puntos mas arriba
	sub 002h		;0d7e
	ld (ix+005h),a		;0d80   ; su Y
	call da_un_paso		;0d83   ; un paso
	call dibuja_objeto		;0d86   ; y lo dibuja
	ret			;0d89
L_0D8A:
	call lee_lados		;0d8a   ; derecha o izquierda
	ld a,(0e002h)		;0d8d   ; disparo del primer mando o espacio
	ld c,a			;0d90
	ld a,(0e005h)		;0d91   ; E005 siempre vale 0: nadie lo escribe
	or c			;0d94   ; cualquiera de los dos
	jr z,L_0DAA		;0d95
	ld a,000h		;0d97   ; se acaba la espera
	ld (0e178h),a		;0d99
	ld hl,0e165h		;0d9c   ; ya estaba pulsado?
	xor a			;0d9f
	cp (hl)			;0da0
	jr nz,L_0DA8		;0da1   ; si, hasta que no se suelte no vale
	set 7,d		;0da3   ; a su aire hasta caer
	set 2,d		;0da5   ; bit 2: salta
	inc (hl)			;0da7   ; no vuelve a saltar hasta que se suelte
L_0DA8:
	jr L_0DAF		;0da8
L_0DAA:
	ld a,000h		;0daa   ; suelto
	ld (0e165h),a		;0dac   ; listo para el salto siguiente
L_0DAF:
	ld a,(ix+001h)		;0daf   ; cambia algo?
	cp d			;0db2
	jr z,L_0DBF		;0db3   ; todo igual: sigue el movimiento en curso
	call cambia_estado		;0db5   ; estado nuevo
	xor a			;0db8
	ld (ix+00ah),a		;0db9   ; desde el primer paso
	ld (ix+009h),a		;0dbc   ; y el primer fotograma
L_0DBF:
	call borde_de_pantalla		;0dbf   ; el borde de la pantalla
	call da_un_paso		;0dc2   ; un paso
	call dibuja_objeto		;0dc5   ; lo dibuja
	ld a,(ix+001h)		;0dc8
	bit 2,a		;0dcb   ; en el cuadro en que salta
	jr z,L_0DD7		;0dcd
	ld a,00dh		;0dcf   ; sonido 13: el salto
	ld b,a			;0dd1
	call suena		;0dd2
	jr L_0DDA		;0dd5
L_0DD7:
	call suenan_pasos		;0dd7   ; los pasos
L_0DDA:
	ret			;0dda
cambia_estado:		; Pone el estado D; si cambia de lado, cambia tambien de juego de dibujos
	xor d			;0ddb   ; lo que ha cambiado (A traia el estado viejo)
	bit 0,a		;0ddc   ; de lado?
	jr z,L_0DF5		;0dde   ; mira hacia el mismo lado
	bit 0,d		;0de0   ; hacia donde
	push de			;0de2
	push ix		;0de3
	jr nz,L_0DEB		;0de5
	ld c,007h		;0de7   ; izquierda: dibujos en 0x3800
	jr L_0DED		;0de9
L_0DEB:
	ld c,006h		;0deb   ; derecha: en 0x3000
L_0DED:
	ld b,006h		;0ded   ; registro 6: cambia los de todos a la vez; los demas estan repetidos en los dos sitios
	call pon_registro		;0def
	pop ix		;0df2
	pop de			;0df4
L_0DF5:
	ld (ix+001h),d		;0df5   ; el estado
	ld a,d			;0df8
	and 007h		;0df9   ; movimiento 0 a 7
	ld (ix+007h),a		;0dfb
	and 0feh		;0dfe   ; la postura, sin el lado
	ld (ix+006h),a		;0e00
	ret			;0e03
kelly_a_su_aire:		; Saltando, subiendo la escalera, en el ascensor o en demostracion
	ld d,a			;0e04
	bit 5,d		;0e05   ; en el ascensor lo mueve 0x031D
	ret nz			;0e07   ; nada que hacer
	bit 2,d		;0e08   ; salta?
	jr z,L_0E1E		;0e0a
	ld a,(ix+00ah)		;0e0c
	cp 004h		;0e0f   ; en los cuatro primeros pasos...
	jr nc,L_0E1E		;0e11   ; en el aire ya no
	ld c,d			;0e13
	call lee_lados		;0e14   ; ...aun se puede elegir hacia donde
	ld a,c			;0e17
	cp d			;0e18
	jr z,L_0E1E		;0e19   ; sigue igual
	call cambia_estado		;0e1b   ; cambia de direccion en pleno salto
L_0E1E:
	bit 3,d		;0e1e   ; escalera?
	jr z,L_0E2C		;0e20
	ld a,(0e164h)		;0e22   ; una vez cada cuatro cuadros
	cp 001h		;0e25
	jr z,L_0E2A		;0e27   ; le toca
	ret			;0e29
L_0E2A:
	jr L_0E4F		;0e2a
L_0E2C:
	bit 6,d		;0e2c   ; demostracion?
	jr z,L_0E4C		;0e2e
	ld a,(0e172h)		;0e30   ; la planta
	and 001h		;0e33   ; impar: a la derecha; par: a la izquierda
	ld c,a			;0e35
	ld a,d			;0e36   ; el estado, con el lado cambiado
	and 0feh		;0e37
	or c			;0e39
	or 002h		;0e3a   ; andando
	ld c,d			;0e3c
	ld d,a			;0e3d
	ld a,c			;0e3e
	cp d			;0e3f
	jr z,L_0E45		;0e40   ; ya iba bien
	call cambia_estado		;0e42   ; da la vuelta
L_0E45:
	push ix		;0e45   ; 0x188B usa IX
	call suenan_pasos		;0e47   ; los pasos, que en demostracion no suenan
	pop ix		;0e4a
L_0E4C:
	call borde_de_pantalla		;0e4c   ; el borde de la pantalla
L_0E4F:
	call da_un_paso		;0e4f   ; un paso
	call dibuja_objeto		;0e52   ; lo dibuja
	ld a,(ix+00ah)		;0e55   ; ha acabado el movimiento?
	or a			;0e58
	jr nz,L_0E6B		;0e59   ; no: sigue
	ld a,(ix+001h)		;0e5b   ; de pie, mirando a donde miraba
	and 001h		;0e5e
	ld (ix+001h),a		;0e60   ; fuera saltar, escalera y bit 7
	ld (ix+007h),a		;0e63   ; quieto
	res 0,a		;0e66
	ld (ix+006h),a		;0e68   ; postura de pie
L_0E6B:
	ret			;0e6b
borde_de_pantalla:		; Al llegar a un lado, la pantalla siguiente; en los extremos del edificio, se para
	ld a,(ix+004h)		;0e6c   ; la X
	cp 0f3h		;0e6f   ; X >= F3
	jp nc,L_0E7A		;0e71
	cp 00eh		;0e74   ; X < 0E
	jp c,L_0E94		;0e76
	ret			;0e79
L_0E7A:
	ld a,(0e167h)		;0e7a   ; la pantalla
	cp 007h		;0e7d   ; la ultima
	jr z,L_0E8A		;0e7f
	inc a			;0e81
	ld (0e166h),a		;0e82   ; la de la derecha
	ld (ix+004h),00fh		;0e85   ; y aparece por la izquierda
	ret			;0e89
L_0E8A:
	bit 0,(ix+001h)		;0e8a   ; si iba hacia fuera
	ret z			;0e8e   ; va hacia dentro
	res 1,(ix+007h)		;0e8f   ; se queda sin andar
	ret			;0e93
L_0E94:
	ld a,(0e167h)		;0e94   ; la primera
	or a			;0e97
	jr z,L_0EA3		;0e98
	dec a			;0e9a
	ld (0e166h),a		;0e9b   ; la de la izquierda
	ld (ix+004h),0f1h		;0e9e   ; y aparece por la derecha
	ret			;0ea2
L_0EA3:
	bit 0,(ix+001h)		;0ea3   ; si iba hacia fuera
	ret nz			;0ea7   ; va hacia dentro
	res 1,(ix+007h)		;0ea8   ; se queda sin andar
	ret			;0eac
lee_lados:		; Pone en D andar y el lado, si se pulsa izquierda o derecha
	ld a,(0e003h)		;0ead
	and 008h		;0eb0   ; izquierda
	jr z,L_0EBF		;0eb2   ; no
	set 1,d		;0eb4   ; anda
	res 0,d		;0eb6   ; mirando a la izquierda
	ld a,000h		;0eb8   ; se acaba la espera
	ld (0e178h),a		;0eba
	jr L_0ECF		;0ebd
L_0EBF:
	ld a,(0e003h)		;0ebf
	and 002h		;0ec2   ; derecha
	jr z,L_0ECF		;0ec4   ; tampoco: sin andar
	set 1,d		;0ec6   ; anda
	set 0,d		;0ec8   ; mirando a la derecha
	ld a,000h		;0eca
	ld (0e178h),a		;0ecc
L_0ECF:
	ret			;0ecf
suenan_pasos:		; Un golpe en los fotogramas 0 y 8 de los 16 del paso
	bit 1,a		;0ed0   ; si anda
	jr z,L_0EF3		;0ed2
	ld a,(0e179h)		;0ed4   ; y se juega
	or a			;0ed7
	jr nz,L_0EF3		;0ed8   ; en demostracion, en silencio
	ld a,(ix+009h)		;0eda   ; el fotograma
	or a			;0edd
	or a			;0ede   ; repetido, sin efecto
	jr nz,L_0EE9		;0edf
	ld a,002h		;0ee1   ; sonido 2: un pie
	ld b,a			;0ee3
	call suena		;0ee4
	jr L_0EF3		;0ee7
L_0EE9:
	cp 008h		;0ee9   ; a mitad del paso
	jr nz,L_0EF3		;0eeb
	ld a,003h		;0eed   ; sonido 3: el otro
	ld b,a			;0eef
	call suena		;0ef0
L_0EF3:
	ret			;0ef3

; ----------------------------------------------------------------------
; ===== EL LADRON =====
; ----------------------------------------------------------------------
mueve_ladron:		; Se le llama en las fases 1 y 3: dos puntos cada dos cuadros, la mitad que Kelly
	ld ix,0e040h		;0ef4   ; el objeto del ladron
	ld iy,0e035h		;0ef8   ; Kelly
	bit 3,(ix+001h)		;0efc   ; en la escalera? Nadie le pone ese bit: el ladron cambia de planta de golpe
	jr z,L_0F20		;0f00
	ld a,(0e164h)		;0f02
	cp 001h		;0f05
	jr nz,L_0F1E		;0f07   ; en una fase de cada cuatro
	ld (ix+009h),000h		;0f09
	call da_un_paso		;0f0d   ; paso de la escalera, que nunca se da
	ld a,(ix+00ah)		;0f10
	or a			;0f13
	jr nz,L_0F1E		;0f14
	res 7,(ix+001h)		;0f16
	res 3,(ix+001h)		;0f1a
L_0F1E:
	jr L_0F29		;0f1e
L_0F20:
	call decide_huida		;0f20   ; hacia donde huye
	call borde_del_ladron		;0f23   ; los bordes
	call da_un_paso		;0f26   ; un paso
L_0F29:
	ld a,(0e168h)		;0f29   ; esta en la pantalla que se ve?
	ld c,a			;0f2c
	ld a,(0e167h)		;0f2d
	cp c			;0f30
	jr nz,L_0F3F		;0f31
	call dibuja_objeto		;0f33   ; lo dibuja
	call suma_medidas		;0f36
	call se_tocan		;0f39   ; lo toca Kelly?
	call nc,atrapado		;0f3c   ; atrapado
L_0F3F:
	ret			;0f3f
decide_huida:		; Hacia donde corre: lejos de Kelly si estan en la misma planta; si no, a la escalera que lo aleja de el
	ld hl,0e171h		;0f40   ; la planta del ladron
	bit 3,(iy+001h)		;0f43   ; Kelly, en la escalera?
	ld a,(0e172h)		;0f47   ; la de Kelly
	jr z,L_0F4D		;0f4a
	dec a			;0f4c   ; aun cuenta como en la de abajo
L_0F4D:
	cp (hl)			;0f4d   ; acarreo si Kelly esta por debajo
	jr nz,L_0F62		;0f4e   ; distinta
	ld a,(0e168h)		;0f50   ; en la misma planta: cuentan las pantallas
	ld c,a			;0f53
	ld a,(0e167h)		;0f54
	cp c			;0f57
	jr nz,L_0F60		;0f58   ; distinta pantalla: quien esta mas a la izquierda
	ld a,(iy+004h)		;0f5a   ; y en la misma pantalla, la X
	cp (ix+004h)		;0f5d   ; la X de los dos
L_0F60:
	jr L_0F67		;0f60   ; acarreo: Kelly esta a su izquierda
L_0F62:
	bit 0,(hl)		;0f62   ; plantas impares: a la derecha se sube
	jr nz,L_0F67		;0f64
	ccf			;0f66   ; en las pares, a la izquierda
L_0F67:
	ld a,(ix+001h)		;0f67   ; su estado
	jr nc,L_0F70		;0f6a   ; sin acarreo, a la izquierda
	set 0,a		;0f6c   ; a la derecha
	jr L_0F72		;0f6e
L_0F70:
	res 0,a		;0f70   ; a la izquierda
L_0F72:
	ld (ix+001h),a		;0f72   ; estado
	ld (ix+006h),a		;0f75   ; postura y movimiento, el mismo numero
	ld (ix+007h),a		;0f78   ; dos puntos por paso
	ret			;0f7b
borde_del_ladron:		; Al salir por un lado cambia de pantalla
	ld a,(ix+004h)		;0f7c   ; la X
	cp 0f0h		;0f7f   ; X >= F0
	jr c,L_0F88		;0f81
	call ladron_a_la_derecha		;0f83
	jr L_0F92		;0f86
L_0F88:
	cp 010h		;0f88   ; X < 10
	jr nc,L_0F91		;0f8a   ; en medio: nada
	call ladron_a_la_izquierda		;0f8c
	jr L_0F92		;0f8f
L_0F91:
	ret			;0f91
L_0F92:
	ld a,(0e168h)		;0f92   ; si ya no se ve, fuera sus sprites
	ld c,a			;0f95
	ld a,(0e167h)		;0f96
	cp c			;0f99   ; la que se ve
	jr z,L_0F9F		;0f9a
	call esconde_objeto		;0f9c
L_0F9F:
	ret			;0f9f
ladron_a_la_derecha:		; La pantalla siguiente o, en la 7, el cambio de planta
	bit 0,(ix+001h)		;0fa0   ; solo si va hacia alli
	ret z			;0fa4   ; va hacia dentro
	ld hl,0e168h		;0fa5   ; su pantalla
	ld a,(hl)			;0fa8
	cp 007h		;0fa9
	jr z,L_0FB4		;0fab   ; la siguiente
	inc (hl)			;0fad   ; una mas
	ld (ix+004h),00fh		;0fae   ; entra por la izquierda
	jr L_0FEC		;0fb2
L_0FB4:
	ld hl,0e171h		;0fb4   ; final del edificio por la derecha
	ld a,(hl)			;0fb7
	or a			;0fb8   ; en la planta baja no hay salida
	jr nz,L_0FC7		;0fb9
	ld a,(ix+001h)		;0fbb
	res 1,a		;0fbe   ; se para
	and 01fh		;0fc0
	ld (ix+007h),a		;0fc2   ; movimiento sin andar: ninguno
	jr L_0FEC		;0fc5
L_0FC7:
	cp 003h		;0fc7   ; en la azotea: se escapa y cuesta una vida
	call z,pierde_vida		;0fc9   ; de esta llamada no se vuelve: acaba en 0x016F
	cp 001h		;0fcc   ; de la primera...
	jr nz,L_0FD5		;0fce
	inc (hl)			;0fd0   ; ...sube a la segunda
	ld a,0e0h		;0fd1   ; 32 puntos mas arriba
	jr L_0FD8		;0fd3
L_0FD5:
	dec (hl)			;0fd5   ; y de la segunda baja a la primera
	ld a,020h		;0fd6   ; 32 puntos mas abajo
L_0FD8:
	add a,(ix+005h)		;0fd8
	ld (ix+005h),a		;0fdb   ; su Y
	ld a,(ix+001h)		;0fde
	res 0,a		;0fe1   ; y vuelve hacia la izquierda
	ld (ix+001h),a		;0fe3
	ld (ix+006h),a		;0fe6
	ld (ix+007h),a		;0fe9
L_0FEC:
	ret			;0fec
ladron_a_la_izquierda:		; La pantalla anterior o, en la 0, el cambio de planta
	bit 0,(ix+001h)		;0fed   ; solo si va hacia alli
	ret nz			;0ff1   ; va hacia dentro
	ld hl,0e168h		;0ff2
	ld a,(hl)			;0ff5   ; pantalla 0?
	or a			;0ff6
	jr z,L_1000		;0ff7
	dec (hl)			;0ff9   ; la anterior
	ld (ix+004h),0f1h		;0ffa   ; entra por la derecha
	jr L_1023		;0ffe
L_1000:
	ld hl,0e171h		;1000   ; final del edificio por la izquierda
	bit 0,(hl)		;1003   ; plantas impares
	jr z,L_100C		;1005
	dec (hl)			;1007   ; baja una
	ld a,020h		;1008   ; 32 puntos mas abajo
	jr L_100F		;100a
L_100C:
	inc (hl)			;100c   ; de la baja y de la segunda, sube una
	ld a,0e0h		;100d   ; 32 puntos mas arriba
L_100F:
	add a,(ix+005h)		;100f
	ld (ix+005h),a		;1012   ; su Y
	ld a,(ix+001h)		;1015
	set 0,a		;1018   ; y vuelve hacia la derecha
	ld (ix+001h),a		;101a
	ld (ix+006h),a		;101d
	ld (ix+007h),a		;1020
L_1023:
	ret			;1023

; ----------------------------------------------------------------------
; ===== LOS ESTORBOS Y EL BOTIN =====
; ----------------------------------------------------------------------
mueve_estorbos:		; Los doce huecos: tres por planta. Cada tipo tiene su rutina en 0x107A
	ld a,(0e17dh)		;1024   ; cuenta de las pelotas
	dec a			;1027
	ld (0e17dh),a		;1028
	ld iy,0e035h		;102b   ; Kelly
	ld ix,0e04bh		;102f   ; el primer hueco
	ld a,000h		;1033
	ld (0e170h),a		;1035   ; planta baja
L_1038:
	ld (0e16eh),ix		;1038   ; el grupo de esta planta, para borrarlo entero
	ld b,003h		;103c   ; tres
L_103E:
	push bc			;103e
	push iy		;103f
	push ix		;1041
	ld a,(ix+000h)		;1043   ; el tipo
	and 03fh		;1046   ; fuera el bit de los sprites
	jr z,siguiente_estorbo		;1048   ; hueco vacio
	sub 002h		;104a   ; del 2 en adelante
	ld hl,DATA_t_estorbos		;104c
	ld e,a			;104f
	ld d,000h		;1050
	add hl,de			;1052   ; dos bytes por tipo
	add hl,de			;1053
	ld e,(hl)			;1054   ; la direccion, en DE
	inc hl			;1055
	ld d,(hl)			;1056
	ex de,hl			;1057   ; HL = la rutina
	jp (hl)			;1058   ; a ella; todas vuelven por 0x1059
siguiente_estorbo:		; Las rutinas de 0x107A acaban aqui
	pop ix		;1059
	pop iy		;105b
	ld de,0000bh		;105d   ; 11 bytes por objeto
	add ix,de		;1060
	pop bc			;1062
	djnz L_103E		;1063   ; los tres
	ld a,(0e170h)		;1065
	inc a			;1068
	ld (0e170h),a		;1069
	cp 004h		;106c   ; las cuatro plantas
	jr nz,L_1038		;106e   ; la siguiente
	ld hl,0e17dh		;1070   ; la cuenta de las pelotas...
	xor a			;1073
	cp (hl)			;1074
	jr nz,L_1079		;1075
	ld (hl),014h		;1077   ; ...20 cuadros mas
L_1079:
	ret			;1079

; ----------------------------------------------------------------------
; DATOS t_estorbos: La rutina de cada tipo, del 2 al 9
;   0x107a..0x108a  (16 bytes)
DATA_t_estorbos:
	defw 010e1h,010d4h,010fbh,01131h,0108ah,0108ah,0114bh,0114bh	; 107a

; ======================================================================
; CODIGO 0x108a..0x184f  (1989 bytes)
; ======================================================================


obj_botin:		; Tipos 6 y 7, la bolsa y el maletin: 50 puntos
	call dibuja_objeto		;108a   ; lo dibuja
	ld a,(0e179h)		;108d   ; en demostracion no se coge nada
	cp 0ffh		;1090
	jp z,siguiente_estorbo		;1092   ; no
	call suma_medidas		;1095   ; lo que miden los dos
	call se_tocan		;1098   ; lo toca Kelly?
	jp c,siguiente_estorbo		;109b   ; no
	call esconde_objeto		;109e   ; esconde su sprite
	ld (ix+000h),000h		;10a1   ; hueco vacio
	ld hl,0e167h		;10a5
	ld a,(0e170h)		;10a8   ; la planta por ocho
	sla a		;10ab   ; tres veces por dos
	sla a		;10ad
	sla a		;10af
	add a,(hl)			;10b1   ; mas la pantalla
	ld c,a			;10b2
	ld b,000h		;10b3
	ld hl,DATA_t_plano		;10b5   ; el plano original
	add hl,bc			;10b8
	ld a,(hl)			;10b9   ; el estorbo que tapaba el botin
	ld hl,0e17fh		;10ba   ; vuelve a su sitio la proxima vez que se entre
	add hl,bc			;10bd
	ld (hl),a			;10be   ; en el plano de esta partida
	ld bc,00050h		;10bf   ; 50 puntos
	call suma_puntos		;10c2   ; el botin no se nota en el tiempo, solo en los puntos
	ld a,004h		;10c5   ; sonido 4
	ld b,a			;10c7
	call suena		;10c8
	ld a,005h		;10cb   ; sonido 5
	ld b,a			;10cd
	call suena		;10ce
	jp siguiente_estorbo		;10d1
obj_radio:		; Tipo 3, la radio: esta quieta y hecha de caracteres
	ld a,(0e164h)		;10d4   ; cada una en un cuadro distinto de cada cuatro
	and 003h		;10d7
	cp b			;10d9   ; le toca a este hueco?
	jr nz,L_10DF		;10da   ; no: en este cuadro no
	call dibuja_objeto		;10dc   ; la dibuja
L_10DF:
	jr L_1101		;10df   ; pero pegar, pega siempre
obj_pelota:		; Tipo 2, la pelota: sube deprisa, sube despacio, baja despacio, baja deprisa
	ld a,(0e17dh)		;10e1   ; cada 20 cuadros
	or a			;10e4
	jr nz,obj_carrito		;10e5   ; no toca cambiar
	ld a,(ix+007h)		;10e7   ; el movimiento...
	ld l,a			;10ea
	and 0f8h		;10eb   ; ...en grupos de ocho
	ld h,a			;10ed
	ld a,l			;10ee
	inc a			;10ef   ; dos mas adelante, sin tocar el lado
	inc a			;10f0
	and 007h		;10f1   ; vuelta al primero
	add a,h			;10f3
	ld (ix+007h),a		;10f4   ; movimiento nuevo
	ld (ix+00ah),000h		;10f7   ; desde el primer paso
obj_carrito:		; Tipo 4, el carrito, y el resto de lo de la pelota
	call da_un_paso		;10fb   ; un paso
	call dibuja_objeto		;10fe   ; lo dibuja
L_1101:
	call asoma_por_el_borde		;1101   ; a medio salir por un lado?
	jp c,siguiente_estorbo		;1104   ; no se ve: no pega
	ld a,(0e179h)		;1107   ; en demostracion no pega
	cp 0ffh		;110a
	jp z,siguiente_estorbo		;110c
	call suma_medidas		;110f   ; lo que miden
	call se_tocan		;1112   ; le da a Kelly?
	jp c,siguiente_estorbo		;1115   ; no
	ld a,006h		;1118   ; sonido 6: el golpe
	ld b,a			;111a
	call suena		;111b
	ld a,0ffh		;111e   ; se esta cobrando el golpe
	ld (0e17ah),a		;1120   ; lo mira 0x11E7: el tiempo se puede acabar mientras se cobra
	call cobra_golpe		;1123   ; 9 segundos menos, contados a toda prisa
	ld a,000h		;1126   ; ya
	ld (0e17ah),a		;1128   ; cobrado
	call quita_estorbos		;112b   ; se lleva los estorbos de esa planta
	jp siguiente_estorbo		;112e
obj_avioneta:		; Tipo 5: si le da a Kelly, cuesta una vida
	call da_un_paso		;1131   ; un paso
	call dibuja_objeto		;1134   ; la dibuja
	ld a,(0e179h)		;1137   ; en demostracion no pega
	cp 0ffh		;113a
	jp z,siguiente_estorbo		;113c
	call suma_medidas		;113f   ; lo que miden
	call se_tocan		;1142   ; le da a Kelly?
	jp c,siguiente_estorbo		;1145   ; no
	jp pierde_vida		;1148   ; una vida
obj_escalera:		; Tipos 8 y 9, las escaleras mecanicas: solo suben
	push ix		;114b   ; IX vuelve a hacer falta abajo
	ld bc,(0e172h)		;114d   ; C = planta de Kelly
	ld de,(0e167h)		;1151   ; E = la pantalla
	call sube_escalera		;1155   ; se ha subido?
	ld hl,0e172h		;1158   ; C trae la planta nueva
	ld a,(hl)			;115b
	cp c			;115c   ; la misma: no ha subido
	jr z,L_1170		;115d
	ld (hl),c			;115f   ; ya cuenta como en la de arriba
	res 7,d		;1160   ; 88 pasa a 08 y 89 a 09: los movimientos de subir
	ld (iy+007h),d		;1162   ; el movimiento
	ld (iy+006h),000h		;1165   ; postura de pie
	push iy		;1169   ; IX = Kelly
	pop ix		;116b
	call dibuja_objeto		;116d   ; lo dibuja
L_1170:
	pop ix		;1170
	ld a,(0e164h)		;1172   ; una fase de cada cuatro
	cp 001h		;1175
	jr nz,L_117C		;1177   ; las otras tres, quieta
	call dibuja_objeto		;1179   ; los peldanos avanzan
L_117C:
	jp siguiente_estorbo		;117c
quita_estorbos:		; Vacia los tres huecos de la planta en la que ha pasado algo
	ld ix,(0e16eh)		;117f   ; el grupo
	ld a,(ix+000h)		;1183   ; el tipo del primero
	cp 003h		;1186   ; radios?
	jr nz,L_118F		;1188
	call borra_radios		;118a   ; borra sus caracteres
	jr L_119A		;118d
L_118F:
	call esconde_objeto		;118f   ; esconde el primero
	ld bc,0000bh		;1192   ; y el segundo
	add ix,bc		;1195
	call esconde_objeto		;1197
L_119A:
	ld ix,(0e16eh)		;119a
	xor a			;119e
	ld (ix+000h),a		;119f   ; los tres, vacios
	ld (ix+00bh),a		;11a2   ; el segundo
	ld (ix+016h),a		;11a5   ; el tercero
	ret			;11a8

; ----------------------------------------------------------------------
; ===== ATRAPAR AL LADRON, PERDER UNA VIDA, ACABAR =====
; ----------------------------------------------------------------------
atrapado:		; Musica, puntos por el tiempo que queda y al nivel siguiente
	call color_normal		;11a9   ; el tiempo deja de parpadear
	ld a,(0e179h)		;11ac   ; en demostracion no suena
	or a			;11af
	jr nz,L_11C4		;11b0   ; en silencio
	ld a,00ah		;11b2   ; sonido 10
	ld b,a			;11b4
	call suena		;11b5
	ld a,00bh		;11b8   ; sonido 11
	ld b,a			;11ba
	call suena		;11bb
	ld a,00ch		;11be   ; sonido 12
	ld b,a			;11c0
	call suena		;11c1
L_11C4:
	ld b,0c8h		;11c4   ; 200 cuadros con todo quieto
L_11C6:
	push bc			;11c6
	ld b,001h		;11c7
	call espera_cuadros		;11c9   ; solo la musica: nadie se mueve
	pop bc			;11cc
	djnz L_11C6		;11cd
	ld hl,0e16ah		;11cf   ; el nivel
	inc (hl)			;11d2   ; uno mas; nada lo frena: despues del 256 vuelve el primero
	ld bc,00100h		;11d3   ; 100 por segundo (BCD)
	ld a,(hl)			;11d6
	cp 009h		;11d7   ; niveles 1 a 8
	jr c,L_11E1		;11d9   ; se queda en 100
	inc b			;11db   ; niveles 9 a 16: 200
	cp 011h		;11dc
	jr c,L_11E1		;11de   ; se queda en 200
	inc b			;11e0   ; del 17 en adelante: 300
L_11E1:
	call cobra_tiempo		;11e1   ; los cuenta uno a uno
	jp empieza_intento		;11e4   ; el nivel siguiente
pierde_vida:		; El tiempo se acaba, la avioneta le da, el ladron se escapa o el marcador se llena
	ld a,(0e17ah)		;11e7   ; si venia de cobrar un golpe
	cp 0ffh		;11ea
	jr nz,L_11F6		;11ec   ; no: vida perdida por otra cosa
	call quita_estorbos		;11ee   ; quita el estorbo que lo dio
	ld a,000h		;11f1
	ld (0e17ah),a		;11f3   ; cobro acabado
L_11F6:
	call color_normal		;11f6   ; el tiempo deja de parpadear
	ld a,(0e1aeh)		;11f9   ; marcador lleno?
	or a			;11fc
	jr nz,L_1213		;11fd   ; entonces es el final bueno
	ld a,007h		;11ff   ; sonido 7
	ld b,a			;1201
	call suena		;1202
	ld a,008h		;1205   ; sonido 8
	ld b,a			;1207
	call suena		;1208
	ld a,009h		;120b   ; sonido 9
	ld b,a			;120d
	call suena		;120e
	jr L_1228		;1211
L_1213:
	call pinta_marcador		;1213   ; pinta el 999999
	ld a,00ah		;1216   ; con la musica de atrapar: sonido 10
	ld b,a			;1218
	call suena		;1219
	ld a,00bh		;121c   ; sonido 11
	ld b,a			;121e
	call suena		;121f
	ld a,00ch		;1222   ; sonido 12
	ld b,a			;1224
	call suena		;1225
L_1228:
	ld b,0c8h		;1228   ; 200 cuadros
L_122A:
	push bc			;122a
	ld b,001h		;122b
	call espera_cuadros		;122d   ; solo la musica
	pop bc			;1230
	djnz L_122A		;1231
	ld a,(0e1aeh)		;1233
	cp 0ffh		;1236   ; con el marcador lleno se acaba aunque queden vidas
	jr nz,L_123D		;1238
	jp fin_de_partida		;123a
L_123D:
	ld hl,0e1a8h		;123d   ; las de reserva
	dec (hl)			;1240   ; una menos
	jp p,L_126A		;1241   ; queda alguna: otro intento, mismo nivel
	ld (hl),000h		;1244   ; no hay menos de cero
fin_de_partida:		; 1.800 cuadros con la pantalla quieta y luego demostraciones
	ld a,0ffh		;1246
	ld (0e179h),a		;1248   ; FF: demostracion
	ld hl,00708h		;124b   ; 30 segundos
	ld (0e17bh),hl		;124e   ; en E17B
L_1251:
	ld b,001h		;1251   ; un cuadro
	call espera_cuadros		;1253   ; se ve la ultima pantalla
	call siguiente_fase		;1256   ; marca la fase, aunque aqui no se mira
	call mira_return		;1259   ; RETURN empieza otra
	call alterna_firma		;125c   ; la firma va cambiando
	ld hl,(0e17bh)		;125f
	dec hl			;1262   ; uno menos
	ld (0e17bh),hl		;1263
	ld a,h			;1266
	or l			;1267
	jr nz,L_1251		;1268   ; da 1.800 vueltas
L_126A:
	jp empieza_intento		;126a   ; y ahora anda solo

; ----------------------------------------------------------------------
; ===== EL RADAR =====
; ----------------------------------------------------------------------
pinta_radar:		; Tres puntos: Kelly (negro), el ladron (blanco) y el ascensor (magenta)
	ld de,0e144h		;126d   ; el sprite 24
	ld hl,0e036h		;1270   ; el estado de Kelly
	bit 5,(hl)		;1273   ; Kelly va en el ascensor...
	jr z,L_1279		;1275
	bit 7,(hl)		;1277   ; ...y con la puerta cerrada?
L_1279:
	jr z,L_1280		;1279   ; no va dentro
	ld a,0e0h		;127b   ; entonces no sale
	ld (de),a			;127d   ; escondido
	jr L_1292		;127e
L_1280:
	ld a,(0e039h)		;1280   ; su X
	add a,008h		;1283   ; el centro
	ld h,a			;1285
	ld a,(0e167h)		;1286   ; su pantalla
	ld l,a			;1289
	ld a,(0e03ah)		;128a   ; su Y
	ld b,00ah		;128d   ; 10 puntos mas arriba
	call punto_del_radar		;128f
L_1292:
	ld a,(0e044h)		;1292   ; el ladron
	ld h,a			;1295
	ld a,(0e168h)		;1296
	ld l,a			;1299
	ld a,(0e045h)		;129a   ; su Y
	ld b,000h		;129d   ; el ladron no lleva correccion
	ld de,0e148h		;129f   ; el sprite 25
	call punto_del_radar		;12a2
	ld h,07ch		;12a5   ; el ascensor: X fija
	ld l,003h		;12a7   ; pantalla 3
	ld a,(0e0d4h)		;12a9   ; su Y, que cambia mientras viaja
	ld b,005h		;12ac   ; 5 puntos
	ld de,0e14ch		;12ae   ; el sprite 26
	call punto_del_radar		;12b1
	ret			;12b4
punto_del_radar:		; De pantalla L, X H e Y A al sitio en el plano: 15 puntos por pantalla, 5 por planta
	sub b			;12b5   ; a la altura del suelo
	srl a		;12b6   ; entre 4
	srl a		;12b8
	ld b,a			;12ba
	add a,a			;12bb   ; por 5
	add a,a			;12bc
	add a,b			;12bd   ; cinco cuartos...
	srl a		;12be   ; entre 8: 32 puntos son 5
	srl a		;12c0
	srl a		;12c2
	add a,096h		;12c4   ; la linea de arriba del radar
	ld (de),a			;12c6   ; Y del sprite
	inc de			;12c7
	ld a,h			;12c8
	srl a		;12c9   ; la X entre 16
	srl a		;12cb
	srl a		;12cd
	srl a		;12cf
	ld b,a			;12d1
	ld a,l			;12d2
	add a,a			;12d3   ; la pantalla
	ld c,a			;12d4
	add a,a			;12d5   ; por 16...
	add a,a			;12d6
	add a,a			;12d7
	sub l			;12d8   ; por 15
	add a,b			;12d9
	add a,040h		;12da   ; el margen izquierdo
	cp 0b7h		;12dc   ; que no se salga
	jr c,L_12E2		;12de   ; cabe
	ld a,0b7h		;12e0   ; el tope
L_12E2:
	ld (de),a			;12e2   ; X del sprite
	ret			;12e3

; ----------------------------------------------------------------------
; ===== SUBIRSE A LA ESCALERA =====
; ----------------------------------------------------------------------
sube_escalera:		; Mira si Kelly ha pisado la rampa y, si es asi, lo pone en el peldano que toca
	ld a,(0e170h)		;12e4   ; la planta de esta escalera
	cp c			;12e7   ; es la de Kelly?
	jp nz,L_1385		;12e8   ; no
	ld a,(iy+001h)		;12eb   ; ya va subiendo?
	cp 088h		;12ee
	jp z,L_1385		;12f0   ; si, no hay que volver a ponerlo
	ld l,(iy+002h)		;12f3   ; la forma de Kelly
	ld h,(iy+003h)		;12f6
	inc hl			;12f9   ; su medio ancho
	ld a,(iy+004h)		;12fa   ; la X de Kelly
	sub (ix+004h)		;12fd   ; distancia al pie de la escalera
	ld b,a			;1300
	jr nc,L_1311		;1301
	ld a,e			;1303   ; en la pantalla 0 sube hacia la izquierda
	or a			;1304
	jr nz,L_130D		;1305
	ld a,b			;1307   ; distancia al reves
	neg		;1308
	add a,(hl)			;130a   ; mas el medio ancho
	jr L_130F		;130b
L_130D:
	ld a,000h		;130d   ; no ha llegado
L_130F:
	jr L_131B		;130f
L_1311:
	ld a,e			;1311   ; en la 7, hacia la derecha
	or a			;1312
	jr nz,L_1319		;1313
	ld a,000h		;1315   ; no ha llegado
	jr L_131B		;1317
L_1319:
	ld a,b			;1319
	add a,(hl)			;131a   ; mas el medio ancho
L_131B:
	sra a		;131b   ; la rampa sube uno por cada dos
	ld (0e175h),a		;131d   ; lo que tendria que haber subido
	ld a,(ix+005h)		;1320   ; altura del pie de la escalera
	sub (iy+005h)		;1323   ; menos la Y de Kelly
	inc hl			;1326   ; los pies de Kelly
	sub (hl)			;1327
	ld (0e176h),a		;1328   ; lo que esta levantado
	ld b,a			;132b
	ld a,(0e175h)		;132c
	cp b			;132f   ; por encima de la rampa: aun no la pisa
	jr c,L_1385		;1330   ; no la pisa
	jr z,L_1385		;1332   ; justo encima tampoco
	ld a,(0e176h)		;1334
	sub (ix+009h)		;1337   ; los peldanos miden tres: segun el fotograma
	jp p,L_1345		;133a
	add a,003h		;133d   ; resto entre 0 y 3
	and 003h		;133f
	sub 003h		;1341   ; lo deja entre -3 y 0
	jr L_1347		;1343
L_1345:
	and 003h		;1345   ; positivo: el resto sin mas
L_1347:
	ld b,a			;1347
	ld a,(0e176h)		;1348   ; lo que esta levantado...
	sub b			;134b   ; ...bajado al peldano justo
	ld (0e177h),a		;134c   ; altura redondeada
	ld (iy+00ah),a		;134f   ; y ese es el paso por el que empieza la subida
	neg		;1352
	add a,(ix+005h)		;1354   ; Y del peldano
	sub (hl)			;1357
	sub 003h		;1358
	ld (iy+005h),a		;135a   ; en la rampa, tres mas arriba
	ld a,(0e177h)		;135d   ; la altura
	sla a		;1360   ; por dos: la distancia
	add a,004h		;1362   ; y cuatro mas
	push af			;1364
	ld a,e			;1365
	or a			;1366   ; hacia que lado
	jr nz,L_136E		;1367
	pop af			;1369
	neg		;136a   ; la izquierda
	jr L_136F		;136c
L_136E:
	pop af			;136e
L_136F:
	add a,(ix+004h)		;136f   ; X del peldano
	ld (iy+004h),a		;1372   ; su X
	ld d,088h		;1375   ; 88: en la escalera y sin mando, hacia la izquierda
	ld a,e			;1377
	cp 007h		;1378
	jr nz,L_137D		;137a   ; en la pantalla 7
	inc d			;137c   ; 89: hacia la derecha
L_137D:
	ld (iy+001h),d		;137d   ; el estado
	ld (iy+009h),000h		;1380   ; fotograma 0
	inc c			;1384   ; una planta mas
L_1385:
	ret			;1385

; ----------------------------------------------------------------------
; ===== MOVER Y DIBUJAR UN OBJETO =====
; ----------------------------------------------------------------------
da_un_paso:		; Suma a X e Y el paso que toca del movimiento (IX+7)
	call lista_de_pasos		;1386   ; la lista de pasos
	ld a,(hl)			;1389   ; cuantos tiene
	cp 000h		;138a   ; ninguno: quieto
	ret z			;138c   ; sin moverse
	push af			;138d
	ld c,(ix+00ah)		;138e   ; por cual va
	ld b,000h		;1391
	add hl,bc			;1393   ; dos bytes por paso
	add hl,bc			;1394
	inc hl			;1395
	ld a,(hl)			;1396   ; lo que se mueve de lado
	add a,(ix+004h)		;1397
	ld (ix+004h),a		;139a   ; su X
	inc hl			;139d
	ld a,(hl)			;139e   ; y de alto
	add a,(ix+005h)		;139f
	ld (ix+005h),a		;13a2   ; su Y
	inc (ix+00ah)		;13a5   ; el siguiente
	pop af			;13a8
	cp (ix+00ah)		;13a9   ; era el ultimo?
	ret nz			;13ac   ; quedan
	ld (ix+00ah),000h		;13ad   ; vuelta al primero
	ret			;13b1
lista_de_pasos:		; HL = la lista del movimiento (IX+7)
	ld a,(ix+007h)		;13b2   ; el numero de movimiento
	ld e,a			;13b5
	ld d,000h		;13b6
	ld hl,DATA_t_movimientos		;13b8   ; tabla de 32 direcciones
	add hl,de			;13bb
	add hl,de			;13bc
	ld e,(hl)			;13bd   ; la direccion, en DE
	inc hl			;13be
	ld d,(hl)			;13bf
	ex de,hl			;13c0
	ret			;13c1
dibuja_objeto:		; Pinta el fotograma que toca y prepara el siguiente
	call busca_postura		;13c2   ; los fotogramas de esta postura
	inc hl			;13c5
	xor a			;13c6
	cp (hl)			;13c7   ; sin fotogramas: nada que pintar
	ret z			;13c8   ; nada
	push hl			;13c9
	inc hl			;13ca
	ld a,(ix+009h)		;13cb   ; por cual va
	or a			;13ce
	jr z,L_13D5		;13cf
L_13D1:
	add hl,bc			;13d1   ; tantas piezas por fotograma
	dec a			;13d2
	jr nz,L_13D1		;13d3   ; hasta el que toca
L_13D5:
	bit 7,(ix+000h)		;13d5   ; sprites o caracteres?
	jr z,L_13E0		;13d9
	call dibuja_sprites		;13db   ; sprites
	jr L_13E3		;13de
L_13E0:
	call dibuja_caracteres		;13e0   ; caracteres
L_13E3:
	pop hl			;13e3
siguiente_fotograma:		; HL apunta a cuantos hay
	ld c,(ix+009h)		;13e4
	ld a,c			;13e7   ; el que se acaba de pintar
	inc a			;13e8
	cp (hl)			;13e9   ; era el ultimo?
	jr nz,L_13ED		;13ea
	xor a			;13ec   ; al primero
L_13ED:
	ld (ix+009h),a		;13ed   ; apuntado
	ret			;13f0
busca_postura:		; HL = los fotogramas de la postura (IX+6); BC = piezas por fotograma
	ld l,(ix+002h)		;13f1   ; la forma
	ld h,(ix+003h)		;13f4
	ld b,000h		;13f7
	ld c,(hl)			;13f9   ; cuantas piezas
	ld a,(ix+000h)		;13fa   ; la casilla 0
	and 03fh		;13fd   ; el tipo
	ld e,a			;13ff
	ld d,000h		;1400
	ld hl,DATA_t_fotogramas		;1402   ; una lista por tipo
	add hl,de			;1405
	add hl,de			;1406
	ld e,(hl)			;1407   ; la direccion, en DE
	inc hl			;1408
	ld d,(hl)			;1409
	ex de,hl			;140a
	ld a,(ix+006h)		;140b   ; la postura
L_140E:
	cp (hl)			;140e   ; es esta?
	ret z			;140f   ; esta es
	inc hl			;1410
	ld e,(hl)			;1411   ; cuantos fotogramas tiene la que hay que saltarse
	inc hl			;1412
L_1413:
	add hl,bc			;1413   ; los salta
	dec e			;1414
	jr nz,L_1413		;1415   ; un fotograma mas alla
	jr L_140E		;1417
dibuja_sprites:		; Coloca las piezas en la copia de la tabla de sprites
	ex de,hl			;1419   ; DE = los numeros de dibujo
	ld l,(ix+002h)		;141a   ; la forma
	ld h,(ix+003h)		;141d
	ld b,(hl)			;1420   ; cuantas piezas
	inc hl			;1421
	ld a,(hl)			;1422   ; medio ancho, para 0x148E
	ld (0e0dah),a		;1423
	inc hl			;1426
	push bc			;1427
	push hl			;1428
	ld c,(ix+008h)		;1429   ; su primer sprite
	sla c		;142c   ; cuatro bytes por sprite
	sla c		;142e
	ld b,000h		;1430
	ld hl,0e0e4h		;1432   ; la copia de la tabla
	add hl,bc			;1435
	ld (0e0deh),hl		;1436   ; donde escribe
	pop hl			;1439
	pop bc			;143a
L_143B:
	push bc			;143b
	push ix		;143c
	ld a,(ix+004h)		;143e   ; la X
	cp 009h		;1441   ; pegado al borde izquierdo?
	jr nc,L_144B		;1443
	add a,020h		;1445   ; 32 puntos mas...
	ld c,080h		;1447   ; ...y el bit que los resta: asi asoma por la izquierda
	jr L_144D		;1449
L_144B:
	ld c,000h		;144b   ; lejos del borde
L_144D:
	inc hl			;144d
	add a,(hl)			;144e   ; mas lo que se desplaza la pieza
	ld (0e0e1h),a		;144f   ; X del sprite
	inc hl			;1452
	call asoma_por_el_borde		;1453   ; carritos y pelotas, a medias en el borde?
	jr nc,L_145C		;1456
	ld a,0e0h		;1458   ; no se ven
	jr L_1460		;145a
L_145C:
	ld a,(ix+005h)		;145c   ; la Y
	add a,(hl)			;145f   ; mas lo de la pieza
L_1460:
	ld (0e0e0h),a		;1460   ; Y del sprite
	ld a,(de)			;1463   ; el dibujo
	ld (0e0e2h),a		;1464   ; dibujo del sprite
	inc hl			;1467
	ld a,(hl)			;1468   ; el color
	or c			;1469   ; con el bit de los 32 puntos
	ld (0e0e3h),a		;146a   ; color del sprite
	push hl			;146d
	push de			;146e
	ld hl,0e0e0h		;146f   ; los cuatro bytes, juntos
	ld de,(0e0deh)		;1472
	ld bc,00004h		;1476   ; a su sprite
	ldir		;1479
	pop de			;147b
	inc de			;147c   ; el dibujo siguiente
	ld bc,00004h		;147d   ; el siguiente
	ld hl,(0e0deh)		;1480
	add hl,bc			;1483
	ld (0e0deh),hl		;1484   ; al sprite siguiente
	pop hl			;1487
	pop ix		;1488
	pop bc			;148a
	djnz L_143B		;148b   ; todas las piezas
	ret			;148d
asoma_por_el_borde:		; Acarreo si una pelota o un carrito no cabe entero en la pantalla
	ld a,(ix+000h)		;148e   ; solo la pelota
	cp 082h		;1491
	jr z,L_149B		;1493   ; pelota
	cp 084h		;1495   ; y el carrito
	jr z,L_149B		;1497   ; carrito
	or a			;1499   ; los demas nunca
	ret			;149a
L_149B:
	ld a,(0e0dah)		;149b   ; el medio ancho
	ld b,a			;149e
	ld a,0f6h		;149f   ; F6 menos eso, por la derecha
	sub b			;14a1
	cp (ix+004h)		;14a2
	jr c,L_14B1		;14a5   ; se sale por la derecha
	ld a,007h		;14a7   ; 7 mas eso, por la izquierda
	add a,b			;14a9
	cp (ix+004h)		;14aa
	jr nc,L_14B1		;14ad   ; se sale por la izquierda
	or a			;14af   ; cabe
	ret			;14b0
L_14B1:
	scf			;14b1   ; no cabe: ni se ve ni pega
	ret			;14b2
dibuja_caracteres:		; Escribe las piezas en la tabla de nombres, una a una
	push ix		;14b3
	ex de,hl			;14b5   ; DE = los caracteres
	ld l,(ix+002h)		;14b6   ; la forma
	ld h,(ix+003h)		;14b9
	ld b,(hl)			;14bc   ; cuantos
	inc hl			;14bd
	inc hl			;14be
	push bc			;14bf
	push hl			;14c0
	call casilla		;14c1   ; la casilla de su X y su Y
	ld (0e0deh),hl		;14c4   ; la guarda
	pop hl			;14c7
	pop bc			;14c8
L_14C9:
	push bc			;14c9
	inc hl			;14ca
	ld c,(hl)			;14cb   ; donde va este, contando desde ella
	inc hl			;14cc
	ld b,(hl)			;14cd
	push hl			;14ce
	ld hl,(0e0deh)		;14cf
	add hl,bc			;14d2   ; su direccion
	ld (0e0dah),hl		;14d3
	ld a,(de)			;14d6   ; el caracter
	push de			;14d7
	ld hl,0e20fh		;14d8   ; de paso por E20F
	ld (hl),a			;14db
	ld de,(0e0dah)		;14dc
	ld bc,00001h		;14e0   ; un byte
	call copia_a_vram		;14e3   ; directo a la VRAM, sin copia en RAM
	pop de			;14e6
	inc de			;14e7   ; el siguiente
	pop hl			;14e8
	pop bc			;14e9
	djnz L_14C9		;14ea   ; todas las piezas
	pop ix		;14ec
	ret			;14ee
casilla:		; HL = casilla de la tabla de nombres en la que cae (IX+4, IX+5)
	ld a,(ix+005h)		;14ef   ; la Y
	and 0f8h		;14f2   ; la fila por ocho...
	ld l,a			;14f4
	ld h,000h		;14f5
	add hl,hl			;14f7   ; ...por 32
	add hl,hl			;14f8
	ld c,(ix+004h)		;14f9   ; la X
	srl c		;14fc   ; la X entre ocho
	srl c		;14fe
	srl c		;1500
	ld b,000h		;1502
	add hl,bc			;1504
	ld bc,01800h		;1505   ; principio de la tabla
	add hl,bc			;1508
	ret			;1509
crea_objeto:		; Copia la plantilla BC en DE y pone a cero fotograma y paso
	push de			;150a
	ld hl,DATA_t_dir_plantillas		;150b   ; las 24 plantillas
	add hl,bc			;150e
	add hl,bc			;150f
	ld e,(hl)			;1510   ; la direccion de la plantilla
	inc hl			;1511
	ld d,(hl)			;1512
	ex de,hl			;1513
	pop de			;1514
	ld bc,00008h		;1515   ; ocho bytes
	ldir		;1518
	ex de,hl			;151a   ; HL = la casilla 8
	inc hl			;151b   ; se salta el numero de sprite
	ld (hl),000h		;151c   ; fotograma 0
	inc hl			;151e
	ld (hl),000h		;151f   ; paso 0
	ret			;1521

; ----------------------------------------------------------------------
; ===== CHOQUES =====
; ----------------------------------------------------------------------
se_tocan:		; Sin acarreo si IX e IY se tocan; E y C, la suma de sus medios anchos y altos
	ld a,(0e036h)		;1522   ; Kelly, dentro del ascensor?
	bit 5,a		;1525
	scf			;1527   ; entonces no le toca nada
	ret nz			;1528   ; no hay choque
	ld a,c			;1529   ; primero en altura
	add a,(ix+005h)		;152a
	cp (iy+005h)		;152d   ; contra la Y del otro
	ret c			;1530   ; el otro esta mas abajo
	ld a,c			;1531
	add a,(iy+005h)		;1532
	cp (ix+005h)		;1535   ; y al reves
	ret c			;1538   ; o mas arriba
	ld a,0ffh		;1539   ; y ahora de lado
	sub (ix+004h)		;153b
	cp e			;153e
	jr c,L_1549		;153f   ; si la suma se sale por la derecha, esta parte no se mira
	ld a,e			;1541
	add a,(ix+004h)		;1542
	cp (iy+004h)		;1545   ; contra la X del otro
	ret c			;1548   ; el otro esta mas a la derecha
L_1549:
	ld a,0ffh		;1549   ; lo mismo con los papeles cambiados
	sub (iy+004h)		;154b
	cp e			;154e
	jr c,L_1559		;154f
	ld a,e			;1551
	add a,(iy+004h)		;1552
	cp (ix+004h)		;1555   ; y al reves
	ret c			;1558   ; o mas a la izquierda
L_1559:
	or a			;1559   ; se tocan
	ret			;155a
suma_medidas:		; E y C = medio ancho y medio alto de IX mas los de IY
	ld l,(ix+002h)		;155b   ; la forma de IX
	ld h,(ix+003h)		;155e
	inc hl			;1561
	ld e,(hl)			;1562   ; medio ancho
	inc hl			;1563
	ld c,(hl)			;1564   ; medio alto
	ld l,(iy+002h)		;1565   ; la de IY
	ld h,(iy+003h)		;1568
	inc hl			;156b
	ld a,(hl)			;156c
	add a,e			;156d   ; suma de anchos
	ld e,a			;156e   ; en E
	inc hl			;156f
	ld a,(hl)			;1570
	add a,c			;1571   ; suma de altos
	ld c,a			;1572   ; en C
	ret			;1573
esconde_objeto:		; Y = E0 en todos sus sprites
	ld l,(ix+002h)		;1574   ; la forma
	ld h,(ix+003h)		;1577
	ld a,h			;157a
	or l			;157b
	ret z			;157c   ; no tiene forma: hueco vacio
	ld b,(hl)			;157d   ; cuantas piezas
	ld e,(ix+008h)		;157e   ; su primer sprite
	sla e		;1581
	sla e		;1583
	ld d,000h		;1585
	ld hl,0e0e4h		;1587   ; en la copia de la tabla
	add hl,de			;158a
	ex de,hl			;158b
	ld hl,0e0deh		;158c   ; un byte de paso
	ld (hl),0e0h		;158f   ; debajo de la pantalla
	push ix		;1591
L_1593:
	push bc			;1593
	push hl			;1594
	push de			;1595
	ld bc,00001h		;1596   ; solo la Y
	ldir		;1599
	pop de			;159b
	ld hl,00004h		;159c   ; cuatro bytes mas alla
	add hl,de			;159f
	ex de,hl			;15a0
	pop hl			;15a1
	pop bc			;15a2
	djnz L_1593		;15a3   ; todas las piezas
	pop ix		;15a5
	ret			;15a7
borra_radios:		; Repinta con fondo los tres sitios donde puede haber una radio
	ld a,(0e170h)		;15a8
	cp 003h		;15ab   ; en la azotea
	jr nz,L_15B3		;15ad
	ld c,05eh		;15af   ; el fondo es el morado, caracter 5E
	jr L_15B5		;15b1
L_15B3:
	ld c,080h		;15b3   ; y en las demas, el verde, 80
L_15B5:
	neg		;15b5   ; planta por 128, desde arriba: cuatro filas
	add a,003h		;15b7   ; 3 menos la planta
	ld e,000h		;15b9
	ld d,a			;15bb
	sra d		;15bc   ; entre dos, con lo que cae a E
	rr e		;15be
	ld hl,018a9h		;15c0   ; la fila de la radio en la azotea
	add hl,de			;15c3
	ld b,002h		;15c4   ; dos filas
L_15C6:
	push bc			;15c6
	ld b,003h		;15c7   ; tres radios
L_15C9:
	push bc			;15c9
	ld a,c			;15ca   ; el caracter de fondo
	ld de,00002h		;15cb   ; de dos caracteres
	push hl			;15ce
	call rellena_vram		;15cf
	pop hl			;15d2
	ld bc,00006h		;15d3   ; a seis casillas una de otra
	add hl,bc			;15d6
	pop bc			;15d7
	djnz L_15C9		;15d8   ; las tres
	ld bc,0000eh		;15da   ; la fila de abajo
	add hl,bc			;15dd
	pop bc			;15de
	djnz L_15C6		;15df   ; las dos filas
	ret			;15e1

; ----------------------------------------------------------------------
; ===== TIEMPO Y PUNTOS =====
; ----------------------------------------------------------------------
parpadea_tiempo:		; En los ultimos diez segundos, el color del marcador corre
	ld a,(0e1a9h)		;15e2   ; el tiempo
	cp 00bh		;15e5   ; 10 o menos (BCD)
	jr c,L_15EA		;15e7   ; queda poco
	ret			;15e9
L_15EA:
	ld hl,0e1b3h		;15ea   ; cada seis cuadros
	dec (hl)			;15ed
	jr nz,L_15F5		;15ee
	ld (hl),006h		;15f0   ; otra vez seis
	call cambia_color		;15f2   ; el color siguiente
L_15F5:
	ret			;15f5
escribe_cifras:		; B bytes BCD a caracteres, de HL hacia atras
	ld de,0e1b8h		;15f6   ; donde se preparan
	ld c,030h		;15f9   ; el caracter "0"
L_15FB:
	ld a,(hl)			;15fb   ; la cifra de la izquierda
	srl a		;15fc   ; los cuatro bits altos
	srl a		;15fe
	srl a		;1600
	srl a		;1602
	add a,c			;1604   ; su caracter
	ld (de),a			;1605
	inc de			;1606
	ld a,(hl)			;1607   ; la de la derecha
	and 00fh		;1608   ; los cuatro bits bajos
	add a,c			;160a
	ld (de),a			;160b
	inc de			;160c   ; el byte siguiente, mas bajo
	dec hl			;160d
	djnz L_15FB		;160e   ; todos los bytes
	ret			;1610
quita_ceros:		; Los ceros de la izquierda, en blanco
	ld hl,0e1b8h		;1611
	ld a,030h		;1614   ; "0"
	ld c,05fh		;1616   ; caracter vacio
L_1618:
	cp (hl)			;1618   ; la primera que no es cero
	ret nz			;1619   ; ya hay cifra: los demas ceros se ven
	ld (hl),c			;161a   ; en blanco
	inc hl			;161b
	djnz L_1618		;161c
	ret			;161e
un_segundo_menos:		; Resta uno al tiempo
	ld a,0ffh		;161f   ; hay que repintar el marcador
	ld (0e1b4h),a		;1621
	ld hl,0e1a9h		;1624
	ld a,(hl)			;1627
	dec a			;1628   ; en decimal
	daa			;1629   ; ajuste decimal
	ld (hl),a			;162a
	ret			;162b
cobra_tiempo:		; Lo que queda de tiempo, a BC puntos por segundo
	ld (0e1b5h),bc		;162c   ; los puntos de cada uno
	call color_normal		;1630   ; deja de parpadear
L_1633:
	ld b,004h		;1633   ; cada cuatro cuadros
	call espera_cuadros		;1635
	call un_segundo_menos		;1638   ; uno menos
	ld a,(0e179h)		;163b   ; en demostracion no puntua
	or a			;163e
	jr nz,L_164E		;163f   ; sin puntos ni campanilla
	ld bc,(0e1b5h)		;1641
	call suma_puntos		;1645   ; los suma
	ld a,00fh		;1648   ; sonido 15
	ld b,a			;164a
	call suena		;164b
L_164E:
	call pinta_marcador		;164e   ; pinta el marcador
	ld a,(0e1a9h)		;1651
	or a			;1654
	jr nz,L_1633		;1655   ; hasta que se acabe
	ret			;1657
suma_puntos:		; BC en BCD: B cientos, C decenas y unidades
	ld a,0ffh		;1658   ; hay que repintar
	ld (0e1b4h),a		;165a
	ld de,0e1aah		;165d   ; las dos cifras de abajo
	ld a,(de)			;1660
	add a,c			;1661   ; suma y ajusta
	daa			;1662
	ld (de),a			;1663
	inc de			;1664   ; las dos de en medio
	ld a,(de)			;1665
	adc a,b			;1666   ; suma con lo que lleva
	daa			;1667
	ld (de),a			;1668
	inc de			;1669
	jr nc,L_1676		;166a   ; no ha pasado de 10.000
	ld hl,0e1a8h		;166c   ; las vidas de reserva
	ld a,(hl)			;166f
	cp 003h		;1670   ; tres como mucho
	jr nc,L_1675		;1672
	inc (hl)			;1674   ; una mas cada 10.000
L_1675:
	scf			;1675   ; el acarreo sigue hacia las dos de arriba
L_1676:
	ld a,(de)			;1676
	adc a,000h		;1677   ; solo el acarreo
	daa			;1679
	ld (de),a			;167a
	ret nc			;167b   ; cabe
	ld a,0ffh		;167c   ; ha pasado de 999.999
	ld (0e1aeh),a		;167e   ; lo miran 0x11F9 y 0x1778
	ld a,099h		;1681   ; se queda en 999999
	ld (de),a			;1683
	dec de			;1684
	ld (de),a			;1685
	dec de			;1686
	ld (de),a			;1687   ; los tres bytes a 99
	jp pierde_vida		;1688   ; y se acaba la partida, con la musica de atrapar
cobra_golpe:		; 9 segundos menos, uno cada cuatro cuadros
	ld a,009h		;168b   ; nueve
	ld (0e1b7h),a		;168d
	ld hl,(0e1b1h)		;1690   ; lo que llevaba gastado el segundo en curso
	ld (0e1b5h),hl		;1693   ; apartado
	ld hl,00004h		;1696   ; segundos de cuatro cuadros
	ld (0e1afh),hl		;1699
	ld (0e1b1h),hl		;169c
L_169F:
	ld b,001h		;169f   ; un cuadro
	call espera_cuadros		;16a1
	call corre_el_tiempo		;16a4   ; el reloj; el resto del juego no se mueve
	ld a,(0e1b1h)		;16a7   ; acaba de caer uno?
	cp 004h		;16aa
	jr nz,L_169F		;16ac   ; no
	ld a,(0e1b7h)		;16ae   ; uno menos por cobrar
	dec a			;16b1
	ld (0e1b7h),a		;16b2
	jr nz,L_169F		;16b5   ; faltan
	ld hl,00078h		;16b7   ; otra vez de 120 cuadros
	ld (0e1afh),hl		;16ba
	ld hl,(0e1b5h)		;16bd   ; y el que estaba a medias, como estaba
	ld (0e1b1h),hl		;16c0
	ret			;16c3
marcador_nuevo:		; Tres vidas de reserva y cero puntos
	ld a,000h		;16c4
	ld (0e1aeh),a		;16c6   ; el marcador no esta lleno
	ld a,003h		;16c9   ; tres
	ld (0e1a8h),a		;16cb   ; en E1A8
	ld hl,0e1aah		;16ce   ; los tres bytes de los puntos
	xor a			;16d1
	ld (hl),a			;16d2
	inc hl			;16d3
	ld (hl),a			;16d4
	inc hl			;16d5
	ld (hl),a			;16d6
tiempo_nuevo:		; 50 segundos
	ld a,0ffh		;16d7   ; hay que repintar
	ld (0e1b4h),a		;16d9
	ld a,050h		;16dc   ; 50 (BCD)
	ld (0e1a9h),a		;16de   ; en E1A9
	ld hl,00078h		;16e1   ; cada uno dura 120 cuadros: dos segundos de reloj
	ld (0e1afh),hl		;16e4
	ld (0e1b1h),hl		;16e7
	ld a,006h		;16ea   ; el parpadeo, cada seis cuadros
	ld (0e1b3h),a		;16ec
	call color_normal		;16ef   ; los colores de siempre
	call pinta_marcador		;16f2
	ret			;16f5
corre_el_tiempo:		; Un cuadro del reloj
	ld hl,(0e1b1h)		;16f6   ; cuadros que le quedan al segundo
	dec hl			;16f9
	ld (0e1b1h),hl		;16fa   ; un cuadro menos
	ld a,h			;16fd
	or l			;16fe   ; aun no
	jr nz,L_170A		;16ff
	ld hl,(0e1afh)		;1701   ; otra vez entero
	ld (0e1b1h),hl		;1704
	call un_segundo_menos		;1707   ; uno menos
L_170A:
	call parpadea_tiempo		;170a   ; parpadea si queda poco
	call pinta_marcador		;170d   ; lo pinta si ha cambiado
	ld a,(0e1a9h)		;1710   ; el tiempo
	or a			;1713
	call z,pierde_vida		;1714   ; a cero: una vida
	ret			;1717
pinta_marcador:		; Vidas, tiempo y puntos, solo si algo ha cambiado
	ld hl,0e1b4h		;1718
	ld a,(hl)			;171b
	cp 0ffh		;171c   ; hay algo nuevo?
	jr nz,L_178F		;171e   ; nada: no se toca la VRAM
	ld (hl),000h		;1720   ; ya no
	ld bc,05f5fh		;1722   ; tres huecos
	ld (0e1b8h),bc		;1725   ; el caracter 5F, vacio
	ld (0e1bah),bc		;1729
	ld bc,00003h		;172d   ; los tres sitios de los sombreros
	ld de,01804h		;1730   ; fila 0, columna 4
	ld hl,0e1b8h		;1733
	call copia_a_vram		;1736   ; borra los que hubiera
	ld hl,0e1a8h		;1739
	ld a,(hl)			;173c
	or a			;173d   ; no queda ninguna
	jr z,L_1757		;173e
	ld bc,03f3fh		;1740   ; tantos sombreros como vidas de reserva
	ld (0e1b8h),bc		;1743   ; el caracter 3F, el sombrero
	ld (0e1bah),bc		;1747
	ld c,(hl)			;174b   ; cuantos
	ld b,000h		;174c
	ld de,01804h		;174e   ; encima de los huecos
	ld hl,0e1b8h		;1751
	call copia_a_vram		;1754
L_1757:
	ld b,001h		;1757   ; un byte
	ld hl,0e1a9h		;1759   ; el tiempo
	call escribe_cifras		;175c   ; dos cifras
	ld b,001h		;175f   ; el cero de la izquierda no se pinta
	call quita_ceros		;1761
	ld bc,00002h		;1764   ; dos caracteres
	ld de,0180fh		;1767   ; fila 0, columna 15
	ld hl,0e1b8h		;176a
	call copia_a_vram		;176d
	ld b,003h		;1770   ; tres bytes
	ld hl,0e1ach		;1772   ; los puntos, desde las cifras altas
	call escribe_cifras		;1775   ; seis cifras
	ld a,(0e1aeh)		;1778   ; lleno: se ven las seis cifras
	or a			;177b
	jr nz,L_1783		;177c
	ld b,005h		;177e   ; cinco ceros de la izquierda como mucho
	call quita_ceros		;1780
L_1783:
	ld bc,00006h		;1783   ; seis caracteres
	ld de,01816h		;1786   ; fila 0, columna 22
	ld hl,0e1b8h		;1789
	call copia_a_vram		;178c
L_178F:
	ret			;178f
color_normal:		; El marcador, gris sobre negro
	ld a,0e1h		;1790   ; E1: tinta 14, fondo 1
	ld (0e1adh),a		;1792
cambia_color:		; Escribe el color del marcador y deja preparado el siguiente
	ld hl,0e1adh		;1795
	ld a,(hl)			;1798   ; el que toca
	ld c,a			;1799
	ld b,a			;179a
	ld (0e1b8h),bc		;179b   ; para los dos grupos de cifras
	add a,010h		;179f   ; la tinta siguiente: da la vuelta a las 16
	ld (hl),a			;17a1   ; preparado para la proxima
	ld bc,00002h		;17a2   ; dos bytes
	ld de,02006h		;17a5   ; los caracteres 30 a 3F
	ld hl,0e1b8h		;17a8
	call copia_a_vram		;17ab
	ret			;17ae

; ----------------------------------------------------------------------
; ===== EL TITULO =====
; ----------------------------------------------------------------------
monta_titulo:		; Pantalla, colores, dibujos y musica
	ld ix,01800h		;17af   ; la pantalla, comprimida
	ld de,DATA_z_titulo		;17b3
	ld hl,00143h		;17b6   ; lo que ocupa comprimida
	call descomprime		;17b9
	ld bc,00020h		;17bc   ; 32 colores
	ld de,02000h		;17bf
	ld hl,DATA_t_colores_titulo		;17c2
	call copia_a_vram		;17c5
	ld ix,00000h		;17c8   ; las bombillas del marco
	ld de,DATA_z_bombillas		;17cc
	ld hl,00020h		;17cf   ; lo que ocupan comprimidas
	call descomprime		;17d2
	ld ix,00300h		;17d5   ; las letras grandes
	ld de,DATA_z_letras		;17d9
	ld hl,00134h		;17dc   ; lo que ocupan comprimidas
	call descomprime		;17df
	ld a,010h		;17e2   ; sonido 16
	ld b,a			;17e4
	call suena		;17e5
	ld a,011h		;17e8   ; sonido 17
	ld b,a			;17ea
	call suena		;17eb
	ld a,012h		;17ee   ; sonido 18
	ld b,a			;17f0
	call suena		;17f1
	ret			;17f4
corren_bombillas:		; Cada cuatro cuadros, un color de sitio: tres encendidas y una apagada
	ld a,(0e1c0h)		;17f5
	dec a			;17f8   ; uno de cada cuatro cuadros
	and 003h		;17f9
	ld (0e1c0h),a		;17fb
	ret nz			;17fe   ; los otros tres, nada
	ld a,(0e1c1h)		;17ff   ; la posicion
	inc a			;1802
	and 003h		;1803   ; cuatro posiciones
	ld (0e1c1h),a		;1805
	ld hl,DATA_t_bombillas		;1808   ; siete colores, y se copian cuatro desde el que toca
	ld b,000h		;180b
	ld c,a			;180d
	add hl,bc			;180e
L_180F:
	ld (0e1beh),hl		;180f
	ld bc,00004h		;1812   ; cuatro grupos de ocho caracteres
	ld de,02000h		;1815   ; los caracteres 00 a 1F
	ld hl,(0e1beh)		;1818
	call copia_a_vram		;181b
	ret			;181e
pinta_rotulo:		; El rotulo de Activision con sus rayas de colores
	ld hl,DATA_t_rayas		;181f   ; las rayas
	ld de,0e134h		;1822   ; los sprites 20 a 23
	ld bc,00010h		;1825
	ldir		;1828
	ld bc,00007h		;182a   ; siete caracteres
	ld de,01aedh		;182d   ; fila 23, columna 13
	ld hl,DATA_t_rotulo		;1830
	call copia_a_vram		;1833
	ret			;1836
pinta_copyright:		; "Copr. 1983,1984", sin rayas
	ld a,0e0h		;1837   ; Y = E0
	ld hl,0e134h		;1839   ; los sprites 20 a 23
	ld b,010h		;183c
L_183E:
	ld (hl),a			;183e   ; escondidos
	inc hl			;183f
	djnz L_183E		;1840
	ld bc,00007h		;1842   ; siete caracteres
	ld de,01aedh		;1845   ; fila 23, columna 13
	ld hl,DATA_t_copyright		;1848
	call copia_a_vram		;184b
	ret			;184e

; ----------------------------------------------------------------------
; DATOS t_bombillas: Tres encendidas y una apagada, y las tres siguientes para
;   poder empezar en cualquiera
;   0x184f..0x1856  (7 bytes)
DATA_t_bombillas:
	defb 0f1h,0f1h,0f1h,011h,0f1h,0f1h,0f1h	; 184f

; ======================================================================
; CODIGO 0x1856..0x198d  (311 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== VRAM, REGISTROS Y SONIDO =====
; ----------------------------------------------------------------------
pon_registro:		; Registro B del VDP con el valor C
	ld a,b			;1856   ; 0x1A16 los quiere al reves
	ld b,c			;1857
	ld c,a			;1858
	jp registro_vdp		;1859

; ----------------------------------------------------------------------
; Leer de la VRAM: nadie llama a 0x185C, y 0x1A2B y 0x1A3A solo se usan desde aqui.
; ----------------------------------------------------------------------
lee_vram_sin_uso:		; Copiaria BC bytes de la VRAM (DE) a la memoria (HL)
	ex de,hl			;185c
	jp copia_de_vram		;185d
rellena_vram:		; DE bytes de la VRAM desde HL con el valor A
	ld b,d			;1860   ; BC = cuantos
	ld c,e			;1861
	jp rellena		;1862
escribe_psg:		; Registro A del PSG con el valor E; en el 7 cuida los puertos de los mandos
	cp 007h		;1865
	jp nz,escribe_psg_directo		;1867   ; los demas, tal cual
	ld a,e			;186a
	and 03fh		;186b   ; quita los dos bits de los puertos
	or 080h		;186d   ; el B de salida y el A de entrada, como los quiere el MSX
	ld e,a			;186f   ; el valor corregido
	ld a,007h		;1870
	jp escribe_psg_directo		;1872
inicia_sonido:		; Calla el PSG y para los cuatro canales
	call calla_psg		;1875
	ld e,0bfh		;1878   ; todo cerrado
	ld a,007h		;187a   ; registro 7, el mezclador
	call escribe_psg		;187c
	ld de,0e00dh		;187f   ; los cuatro canales
	ld hl,DATA_t_canales		;1882   ; sus valores de partida
	ld bc,00028h		;1885   ; 40 bytes
	ldir		;1888
	ret			;188a
suena:		; Empieza el sonido B: la tabla dice donde estan sus notas y en que canal va
	ld hl,DATA_t_sonidos		;188b   ; la tabla
	dec b			;188e   ; cuenta desde uno
	ld c,b			;188f
	ld b,000h		;1890
	add hl,bc			;1892   ; cuatro bytes por sonido
	add hl,bc			;1893
	add hl,bc			;1894
	add hl,bc			;1895
	ld c,(hl)			;1896   ; las notas
	inc hl			;1897
	ld b,(hl)			;1898
	inc hl			;1899
	ld e,(hl)			;189a   ; el canal
	inc hl			;189b
	ld d,(hl)			;189c
	push de			;189d
	pop ix		;189e   ; IX = el canal
	ld (ix+002h),c		;18a0   ; por donde empieza
	ld (ix+003h),b		;18a3
	ld a,001h		;18a6   ; la primera nota, en el cuadro siguiente
	ld (ix+001h),a		;18a8
	ld a,0feh		;18ab   ; en marcha; lo que sonara en ese canal se corta
	ld (ix+000h),a		;18ad
	ret			;18b0
toca_sonido:		; Un cuadro de los cuatro canales
	xor a			;18b1
	ld (0e20ah),a		;18b2   ; canales de tono
	ld ix,0e00dh		;18b5   ; canal A
	call toca_canal		;18b9
	ld ix,0e017h		;18bc   ; canal B
	call toca_canal		;18c0
	ld ix,0e021h		;18c3   ; canal C
	call toca_canal		;18c7
	ld a,0ffh		;18ca   ; canal de ruido
	ld (0e20ah),a		;18cc   ; marcado con FF
	ld ix,0e02bh		;18cf   ; y sigue en la rutina de abajo
toca_canal:		; Lleva la nota en curso y, cuando acaba, lee la siguiente
	ld a,(ix+000h)		;18d3
	inc a			;18d6   ; FF: parado
	ret z			;18d7
	dec (ix+001h)		;18d8   ; un cuadro menos
	ret nz			;18db   ; la nota sigue
	ld l,(ix+002h)		;18dc   ; las notas
	ld h,(ix+003h)		;18df
	ld a,(hl)			;18e2
	inc hl			;18e3
	cp 010h		;18e4   ; 10: fin
	jp z,acaba_canal		;18e6
	bit 5,a		;18e9   ; bit 5: silencio
	jp z,L_18FC		;18eb
	and 01fh		;18ee   ; sus cuadros
	ld (ix+001h),a		;18f0   ; lo que dura
	ld (ix+002h),l		;18f3
	ld (ix+003h),h		;18f6
	jp cierra_canal		;18f9   ; cierra el canal
L_18FC:
	ld e,(hl)			;18fc   ; periodo, parte baja
	inc hl			;18fd
	ld d,(hl)			;18fe   ; parte alta y volumen
	inc hl			;18ff
	ld a,(hl)			;1900   ; lo que dura
	inc hl			;1901
	ld (ix+001h),a		;1902
	ld (ix+002h),l		;1905
	ld (ix+003h),h		;1908
	push de			;190b
	ld a,(ix+008h)		;190c   ; el numero de canal
	sla a		;190f   ; su registro de periodo
	call escribe_psg		;1911   ; con el ruido (canal 3) es el 6, su periodo
	pop de			;1914
	ld a,(0e20ah)		;1915
	or a			;1918
	jr nz,volumen_del_ruido		;1919   ; el volumen del ruido va por otro lado
	push de			;191b
	ld a,d			;191c   ; los cuatro bits altos del periodo
	and 00fh		;191d
	ld e,a			;191f   ; los cuatro de arriba del periodo
	ld a,(ix+008h)		;1920   ; el canal
	sla a		;1923
	inc a			;1925   ; el registro siguiente
	call escribe_psg		;1926
	pop de			;1929
	ld a,d			;192a   ; los cuatro bits de arriba...
	and 0f0h		;192b
	cpl			;192d   ; ...al reves: en la ROM es cuanto se baja, no el volumen
	srl a		;192e   ; y a su sitio
	srl a		;1930
	srl a		;1932
	srl a		;1934
	ld e,a			;1936
	ld a,(ix+008h)		;1937
	add a,008h		;193a   ; registro de volumen
	call escribe_psg		;193c   ; volumen
	jp abre_canal		;193f   ; abre el canal
acaba_canal:		; Marca el canal como parado y lo cierra
	ld a,0ffh		;1942   ; FF: parado
	ld (ix+000h),a		;1944
cierra_canal:		; Cierra su bit del mezclador y baja el volumen
	ld a,(ix+009h)		;1947   ; el bit del canal
	ld b,a			;194a
	ld a,007h		;194b   ; registro 7
	call lee_psg		;194d   ; como esta ahora
	or b			;1950   ; a uno: cerrado
	ld e,a			;1951
	ld a,007h		;1952
	call escribe_psg		;1954
	ld a,(ix+008h)		;1957   ; el canal
	cp 002h		;195a   ; el C no: lo comparte con el ruido
	ret z			;195c   ; el C se queda como esta
	ld e,000h		;195d   ; volumen 0
	add a,008h		;195f
	call escribe_psg		;1961
	ret			;1964
abre_canal:		; A cero su bit del mezclador
	ld a,(ix+009h)		;1965   ; todos menos el suyo
	cpl			;1968
	ld b,a			;1969
	ld a,007h		;196a   ; registro 7
	call lee_psg		;196c   ; como esta ahora
	and b			;196f   ; abierto
	ld e,a			;1970
	ld a,007h		;1971
	call escribe_psg		;1973
	ret			;1976
volumen_del_ruido:		; El ruido sale por el canal C
	ld a,d			;1977
	and 0f0h		;1978   ; la bajada
	cpl			;197a   ; al reves
	srl a		;197b
	srl a		;197d
	srl a		;197f
	srl a		;1981
	ld e,a			;1983
	ld a,00ah		;1984   ; registro 10: el volumen del C
	call escribe_psg		;1986   ; volumen del ruido
	jp abre_canal		;1989   ; y abre el ruido
nada:		; Un `ret`
	ret			;198c

; ----------------------------------------------------------------------
; DATOS t_canales: Como empiezan los cuatro canales: parado, y al final su
;   numero y su bit del mezclador
;   0x198d..0x19b5  (40 bytes)
DATA_t_canales:
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 198d  ..........
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,001h,002h	; 1997  ..........
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,002h,004h	; 19a1  ..........
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,003h,020h	; 19ab  ......... 

; ======================================================================
; CODIGO 0x19b5..0x19f0  (59 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== MANDO Y TECLADO =====
; ----------------------------------------------------------------------
lee_mando:		; Disparo en E002 y direccion en E003; cada lectura vale solo si se repite dos veces
	ld a,001h		;19b5   ; mando 1 y, si no, el teclado
	call lee_disparo		;19b7
	ld b,a			;19ba   ; lo de ahora
	ld a,(0e20dh)		;19bb   ; lo de la vez anterior
	cp b			;19be   ; igual?
	jr z,L_19C7		;19bf   ; dos lecturas seguidas iguales
	ld a,b			;19c1
	ld (0e20dh),a		;19c2   ; no: a esperar a la siguiente
	jr L_19CF		;19c5
L_19C7:
	or a			;19c7   ; suelto
	jr z,L_19CC		;19c8
	ld a,040h		;19ca   ; pulsado: 40
L_19CC:
	ld (0e002h),a		;19cc   ; en su sitio
L_19CF:
	ld a,001h		;19cf   ; lo mismo con la direccion
	call lee_direccion		;19d1
	ld b,a			;19d4
	ld a,(0e20bh)		;19d5
	cp b			;19d8   ; igual que antes?
	jr z,L_19E0		;19d9
	ld a,b			;19db
	ld (0e20bh),a		;19dc   ; para comparar la proxima vez
	ret			;19df
L_19E0:
	call direccion_a_bits		;19e0   ; de 0-8 a cuatro bits
	ld (0e003h),a		;19e3   ; en su sitio
	ret			;19e6
direccion_a_bits:		; La direccion A (0 a 8), en los cuatro bits de E003
	ld e,a			;19e7
	ld d,000h		;19e8   ; una posicion por direccion
	ld hl,DATA_t_direcciones		;19ea
	add hl,de			;19ed
	ld a,(hl)			;19ee
	ret			;19ef

; ----------------------------------------------------------------------
; DATOS t_direcciones: Los cuatro bits de cada una de las nueve direcciones
;   0x19f0..0x19f9  (9 bytes)
DATA_t_direcciones:
	defb 000h,001h,003h,002h,006h,004h,00ch,008h,009h	; 19f0  .........

; ======================================================================
; CODIGO 0x19f9..0x1afa  (257 bytes)
; ======================================================================


calla_y_borra:		; Volumen a cero y E000-E00B y E20B-E20E a cero
	call calla_psg		;19f9
	xor a			;19fc
	ld (0e20bh),a		;19fd   ; las lecturas del mando
	ld (0e20ch),a		;1a00
	ld (0e20dh),a		;1a03
	ld (0e20eh),a		;1a06
	ld b,00ch		;1a09   ; doce bytes
	ld hl,0e000h		;1a0b
L_1A0E:
	ld (hl),a			;1a0e
	inc hl			;1a0f
	djnz L_1A0E		;1a10
	ret			;1a12
estado_vdp:		; Leer el estado apaga la peticion de interrupcion
	in a,(099h)		;1a13   ; el valor no se usa
	ret			;1a15
registro_vdp:		; Registro C con el valor B, y copia en E210
	ld a,b			;1a16
	di			;1a17   ; que nada se cuele entre los dos bytes
	out (099h),a		;1a18   ; el valor
	ld a,c			;1a1a
	or 080h		;1a1b   ; el numero, con el bit 7
	out (099h),a		;1a1d
	ei			;1a1f
	push hl			;1a20
	ld a,b			;1a21
	ld b,000h		;1a22
	ld hl,0e210h		;1a24   ; una copia por registro, que no lee nadie
	add hl,bc			;1a27
	ld (hl),a			;1a28
	pop hl			;1a29
	ret			;1a2a
copia_de_vram:		; BC bytes de la VRAM desde HL a DE
	call direccion_de_lectura		;1a2b
	ex (sp),hl			;1a2e   ; dos cambios que se anulan: tiempo para el VDP
	ex (sp),hl			;1a2f
L_1A30:
	in a,(098h)		;1a30   ; un byte
	ld (de),a			;1a32
	inc de			;1a33
	dec bc			;1a34   ; cuantos quedan
	ld a,c			;1a35
	or b			;1a36
	jr nz,L_1A30		;1a37
	ret			;1a39
direccion_de_lectura:		; Prepara el VDP para leer desde HL
	ld a,l			;1a3a
	di			;1a3b
	out (099h),a		;1a3c   ; primero la parte baja
	ld a,h			;1a3e
	and 03fh		;1a3f   ; bit 6 a cero: leer
	out (099h),a		;1a41
	ei			;1a43
	ret			;1a44
copia_a_vram:		; BC bytes de HL a la direccion DE de la VRAM
	ex de,hl			;1a45   ; HL = VRAM, DE = origen
	call direccion_de_escritura		;1a46
L_1A49:
	ld a,(de)			;1a49   ; un byte
	out (098h),a		;1a4a
	inc de			;1a4c
	dec bc			;1a4d   ; cuantos quedan
	ld a,c			;1a4e
	or b			;1a4f
	jr nz,L_1A49		;1a50
	ret			;1a52
direccion_de_escritura:		; Prepara el VDP para escribir desde HL
	ld a,l			;1a53
	di			;1a54   ; que nada se cuele entre los dos bytes
	out (099h),a		;1a55   ; primero la parte baja
	ld a,h			;1a57
	and 03fh		;1a58
	or 040h		;1a5a   ; bit 6 a uno: escribir
	out (099h),a		;1a5c
	ei			;1a5e
	ret			;1a5f
rellena:		; BC bytes de la VRAM desde HL con A
	push af			;1a60
	call direccion_de_escritura		;1a61
L_1A64:
	pop af			;1a64   ; el mismo valor
	out (098h),a		;1a65
	push af			;1a67
	dec bc			;1a68   ; cuantos quedan
	ld a,c			;1a69
	or b			;1a6a
	jr nz,L_1A64		;1a6b
	pop af			;1a6d
	ret			;1a6e
calla_psg:		; Volumen 0 en los tres canales y solo los tonos abiertos
	push hl			;1a6f
	push de			;1a70
	push bc			;1a71
	push af			;1a72
	xor a			;1a73   ; los tres
L_1A74:
	push hl			;1a74
	push de			;1a75
	push bc			;1a76
	push af			;1a77
	pop af			;1a78
	add a,008h		;1a79   ; registro de volumen
	ld e,000h		;1a7b   ; cero
	call escribe_psg_directo		;1a7d
	sub 008h		;1a80   ; vuelve al numero de canal
	push af			;1a82   ; `push` y `pop` sin efecto, y una suma de DE a HL que no usa nadie
	pop af			;1a83
	pop bc			;1a84
	pop hl			;1a85
	pop de			;1a86
	add hl,de			;1a87
	ex de,hl			;1a88
	inc a			;1a89
	cp 003h		;1a8a   ; tres canales
	jr c,L_1A74		;1a8c
	ld a,007h		;1a8e   ; registro 7
	ld e,0b8h		;1a90   ; tonos abiertos, ruidos cerrados
	call escribe_psg_directo		;1a92
	pop af			;1a95
	pop bc			;1a96
	pop de			;1a97
	pop hl			;1a98
	ret			;1a99
escribe_psg_directo:		; Registro A del PSG con el valor E
	di			;1a9a   ; que la interrupcion no cambie el registro elegido
	out (0a0h),a		;1a9b   ; elige el registro
	push af			;1a9d
	ld a,e			;1a9e
	out (0a1h),a		;1a9f   ; y escribe
	ei			;1aa1
	pop af			;1aa2
	ret			;1aa3
lee_puerto_mandos:		; El registro 14
	ld a,00eh		;1aa4   ; los mandos
lee_psg:		; El registro A del PSG
	out (0a0h),a		;1aa6
	in a,(0a2h)		;1aa8   ; su valor
	ret			;1aaa
lee_direccion:		; A: 0 el teclado, 1 el mando 1 y si no el teclado, 2 el mando 2
	dec a			;1aab
	jp m,direccion_de_cursores		;1aac   ; 0
	jp nz,direccion_de_mando		;1aaf   ; 2
	call direccion_de_mando		;1ab2   ; el mando 1
	or a			;1ab5
	ret nz			;1ab6   ; algo hay
	jr direccion_de_cursores		;1ab7   ; si no, el teclado
direccion_de_mando:
	call elige_mando		;1ab9
	ld hl,DATA_t_mando		;1abc   ; tabla para los mandos
L_1ABF:
	and 00fh		;1abf   ; cuatro bits
	ld e,a			;1ac1
	ld d,000h		;1ac2
	add hl,de			;1ac4
	ld a,(hl)			;1ac5   ; de 0 (centro) a 8, en el sentido del reloj desde arriba
	ret			;1ac6
direccion_de_cursores:
	call fila_8		;1ac7   ; fila 8 del teclado
	rrca			;1aca   ; los cursores estan en los cuatro bits de arriba
	rrca			;1acb
	rrca			;1acc
	rrca			;1acd
	ld hl,DATA_t_cursores		;1ace   ; tabla para los cursores
	jr L_1ABF		;1ad1
elige_mando:		; Lee el mando A (0 el primero)
	ld b,a			;1ad3
	ld a,00fh		;1ad4   ; registro 15: elige el mando
	di			;1ad6
	call lee_psg		;1ad7
	djnz L_1AE2		;1ada   ; solo A = 1 va por aqui: el segundo mando
	and 0dfh		;1adc   ; bits del segundo mando
	or 04ch		;1ade
	jr L_1AE6		;1ae0
L_1AE2:
	and 0afh		;1ae2   ; el primero
	or 003h		;1ae4   ; los disparos, como entradas
L_1AE6:
	out (0a1h),a		;1ae6
	call lee_puerto_mandos		;1ae8   ; los lee
	ei			;1aeb
	ret			;1aec
fila_8:		; Cursores y espacio
	di			;1aed
	in a,(0aah)		;1aee   ; el puerto C del PPI
	and 0f0h		;1af0
	add a,008h		;1af2   ; fila 8
	out (0aah),a		;1af4
	in a,(0a9h)		;1af6   ; un 0 por tecla pulsada
	ei			;1af8
	ret			;1af9

; ----------------------------------------------------------------------
; DATOS t_mando: Los bits del mando, a direccion de 0 a 8
;   0x1afa..0x1b0a  (16 bytes)
DATA_t_mando:
	defb 000h,005h,001h,000h,003h,004h,002h,003h,007h,006h,008h,007h,000h,005h,001h,000h	; 1afa  ................

; ----------------------------------------------------------------------
; DATOS t_cursores: Lo mismo para los cursores
;   0x1b0a..0x1b1a  (16 bytes)
DATA_t_cursores:
	defb 000h,003h,005h,004h,001h,002h,000h,003h,007h,000h,006h,005h,008h,001h,007h,000h	; 1b0a  ................

; ======================================================================
; CODIGO 0x1b1a..0x1c1d  (259 bytes)
; ======================================================================


lee_disparo:		; A: 0 el espacio, 1 el mando 1 y si no el espacio, 2 el mando 2
	dec a			;1b1a
	jp m,espacio		;1b1b   ; 0
	and 001h		;1b1e
	jp nz,disparo_de_mando		;1b20   ; 2, que nadie pide
	call disparo_de_mando		;1b23   ; el mando 1
	or a			;1b26
	ret nz			;1b27   ; pulsado
	jr espacio		;1b28   ; si no, el espacio
disparo_de_mando:
	call elige_mando		;1b2a
	cpl			;1b2d   ; pulsado = 0; se le da la vuelta
	ld b,030h		;1b2e   ; los dos botones
	and b			;1b30
	ret z			;1b31
	ld a,0ffh		;1b32   ; FF: pulsado
	ret			;1b34
espacio:
	call fila_8		;1b35
	and 001h		;1b38   ; bit 0
	sub 001h		;1b3a   ; con 0 (pulsada) hay acarreo
	sbc a,a			;1b3c   ; FF o 0
	ret			;1b3d
teclas_de_control:		; STOP reinicia; ESC para el juego
	in a,(0aah)		;1b3e
	and 0f0h		;1b40   ; fila 7
	or 007h		;1b42
	out (0aah),a		;1b44
	in a,(0a9h)		;1b46
	and 010h		;1b48   ; bit 4: STOP
	jp z,reinicia		;1b4a   ; STOP
	ld a,(0e218h)		;1b4d   ; estaba saliendo de una pausa?
	or a			;1b50
	jr nz,L_1B89		;1b51   ; si, a ver si ya se ha soltado
	in a,(0aah)		;1b53   ; fila 7
	and 0f0h		;1b55
	add a,007h		;1b57
	out (0aah),a		;1b59
	in a,(0a9h)		;1b5b
	and 004h		;1b5d   ; bit 2: ESC
	ret nz			;1b5f   ; ESC sin pulsar
	ld e,0bfh		;1b60   ; todo cerrado
	ld a,007h		;1b62   ; registro 7: silencio
	call escribe_psg		;1b64
L_1B67:
	in a,(0aah)		;1b67   ; espera a que se suelte ESC
	and 0f0h		;1b69
	add a,007h		;1b6b
	out (0aah),a		;1b6d
	in a,(0a9h)		;1b6f
	and 004h		;1b71
	jr z,L_1B67		;1b73   ; sigue pulsada
L_1B75:
	in a,(0aah)		;1b75   ; y a que se vuelva a pulsar
	and 0f0h		;1b77
	add a,007h		;1b79
	out (0aah),a		;1b7b
	in a,(0a9h)		;1b7d
	and 004h		;1b7f
	jr nz,L_1B75		;1b81   ; sigue parado
	ld a,0ffh		;1b83   ; FF: aun esta pulsada
	ld (0e218h),a		;1b85
	ret			;1b88
L_1B89:
	in a,(0aah)		;1b89   ; hasta que se suelte no vuelve a contar
	and 0f0h		;1b8b
	add a,007h		;1b8d
	out (0aah),a		;1b8f
	in a,(0a9h)		;1b91
	and 004h		;1b93
	ret z			;1b95
	xor a			;1b96   ; ya se puede parar otra vez
	ld (0e218h),a		;1b97
	ret			;1b9a
reinicia:		; STOP: como encender el ordenador
	ld b,082h		;1b9b   ; apaga la pantalla y la interrupcion
	ld c,001h		;1b9d
	call registro_vdp		;1b9f
	ld e,0bfh		;1ba2   ; todo cerrado
	ld a,007h		;1ba4
	call escribe_psg		;1ba6
L_1BA9:
	in a,(0a9h)		;1ba9   ; espera a que se suelte
	and 010h		;1bab
	jr z,L_1BA9		;1bad
	jp init		;1baf   ; y vuelta a empezar, titulo incluido
tecla_return:		; Distinto de cero si esta pulsada
	in a,(0aah)		;1bb2
	and 0f0h		;1bb4   ; fila 7
	or 007h		;1bb6
	out (0aah),a		;1bb8
	in a,(0a9h)		;1bba
	and 080h		;1bbc   ; bit 7: RETURN
	jr z,L_1BC2		;1bbe   ; pulsada
	xor a			;1bc0   ; suelta
	ret			;1bc1
L_1BC2:
	dec a			;1bc2   ; pulsada: FF
	ret			;1bc3

; ----------------------------------------------------------------------
; ===== DESCOMPRIMIR A LA VRAM =====
; 00-3F: ese numero de bytes tal cual. 40-7F: el byte siguiente repetido (6 bits de abajo). 80-9F: ceros.
; A0-BF: bytes a FF (5 bits de abajo).
; ----------------------------------------------------------------------
descomprime:		; HL bytes comprimidos que empiezan en DE, a la VRAM desde IX
	add hl,de			;1bc4   ; DE = el final
	ex de,hl			;1bc5
L_1BC6:
	ld a,(hl)			;1bc6   ; la orden
	bit 7,a		;1bc7   ; bit 7: ceros o FF
	jr nz,L_1BEF		;1bc9
	bit 6,a		;1bcb   ; bit 6: repetido
	jr nz,L_1BE8		;1bcd
	ld c,a			;1bcf   ; tantos bytes tal cual
	ld b,000h		;1bd0
	inc hl			;1bd2
	push bc			;1bd3
	push de			;1bd4
	push hl			;1bd5
	push ix		;1bd6
	push ix		;1bd8   ; DE = destino
	pop de			;1bda
	call copia_a_vram		;1bdb   ; los copia
	pop ix		;1bde
	pop hl			;1be0
	pop de			;1be1
	pop bc			;1be2
	add hl,bc			;1be3   ; detras de ellos
	add ix,bc		;1be4   ; avanza el destino
	jr L_1C15		;1be6   ; a mirar si se ha acabado
L_1BE8:
	and 03fh		;1be8   ; cuantas veces
	ld c,a			;1bea
	inc hl			;1beb
	ld a,(hl)			;1bec   ; que byte
	jr L_1BFE		;1bed
L_1BEF:
	bit 5,a		;1bef   ; bit 5: FF
	jr nz,L_1BF9		;1bf1   ; si no, ceros
	and 01fh		;1bf3
	ld c,a			;1bf5
	xor a			;1bf6   ; el 0
	jr L_1BFE		;1bf7
L_1BF9:
	and 01fh		;1bf9   ; cuantos
	ld c,a			;1bfb
	ld a,0ffh		;1bfc   ; el FF
L_1BFE:
	ld b,000h		;1bfe
	push bc			;1c00
	push de			;1c01
	push hl			;1c02
	push ix		;1c03
	ld d,b			;1c05   ; DE = cuantos
	ld e,c			;1c06
	push ix		;1c07   ; HL = destino
	pop hl			;1c09
	call rellena_vram		;1c0a   ; lo repite
	pop ix		;1c0d
	pop hl			;1c0f
	pop de			;1c10
	pop bc			;1c11
	add ix,bc		;1c12   ; avanza el destino
	inc hl			;1c14   ; la orden siguiente
L_1C15:
	push hl			;1c15
	and a			;1c16
	sbc hl,de		;1c17   ; se ha llegado al final?
	pop hl			;1c19
	jr nz,L_1BC6		;1c1a   ; sigue
	ret			;1c1c

; ----------------------------------------------------------------------
; DATOS previo_1c1d: Un 2 delante de los datos comprimidos, que nadie lee
;   0x1c1d..0x1c1e  (1 bytes)
DATA_previo_1c1d:
	defb 002h	; 1c1d

; ----------------------------------------------------------------------
; DATOS z_sprites: Comprimido: los dibujos de sprite 60 a FF, los mismos en
;   los dos juegos
;   0x1c1e..0x1f56  (824 bytes)
DATA_z_sprites:
	defb 084h,001h,0ffh,08fh,001h,0f8h,090h,002h,0ffh,0ffh,08eh,002h,0f0h,0e0h,095h,044h	; 1c1e  ...............D
	defb 007h,08ch,004h,0c0h,060h,0c0h,0c0h,08ah,002h,007h,007h,08eh,023h,0c0h,0c0h,000h	; 1c2e  ....`.......#...
	defb 080h,000h,000h,007h,000h,007h,000h,007h,000h,007h,000h,007h,000h,00eh,000h,018h	; 1c3e  ................
	defb 000h,018h,000h,080h,000h,0c0h,000h,0f0h,000h,0c0h,000h,0f0h,000h,01ch,000h,00ch	; 1c4e  ................
	defb 084h,03fh,007h,000h,007h,000h,007h,000h,007h,000h,007h,000h,00eh,000h,018h,000h	; 1c5e  .?..............
	defb 010h,000h,080h,000h,0f0h,000h,0c0h,000h,0e0h,000h,0f8h,000h,00ch,000h,00eh,000h	; 1c6e  ................
	defb 000h,007h,000h,01fh,000h,037h,000h,037h,000h,007h,000h,06fh,000h,07eh,000h,040h	; 1c7e  .....7.7...o.~.@
	defb 000h,0c0h,000h,0f8h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0f0h,000h,038h,000h,018h	; 1c8e  .............8..
	defb 000h,00eh,000h,00fh,000h,03fh,000h,037h,000h,037h,000h,007h,000h,07eh,000h,058h	; 1c9e  .....?.7.7...~.X
	defb 083h,03fh,0d8h,000h,0f8h,000h,0c0h,000h,0c0h,000h,0e0h,000h,030h,000h,018h,000h	; 1cae  .?..........0...
	defb 01ch,007h,000h,01fh,000h,037h,000h,00fh,000h,007h,000h,007h,000h,006h,000h,006h	; 1cbe  .....7..........
	defb 000h,080h,000h,0c0h,000h,0f0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h	; 1cce  ................
	defb 000h,000h,00fh,000h,037h,000h,01fh,000h,007h,000h,007h,000h,006h,000h,006h,000h	; 1cde  ....7...........
	defb 007h,03fh,000h,0c0h,000h,0d8h,000h,0e0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0c0h	; 1cee  .?..............
	defb 000h,0e0h,007h,000h,00fh,000h,00fh,000h,007h,000h,007h,000h,00fh,000h,00ch,000h	; 1cfe  ................
	defb 018h,000h,0c0h,000h,0c0h,000h,0e0h,000h,0c0h,000h,0c0h,000h,0c0h,000h,0e0h,000h	; 1d0e  ................
	defb 070h,000h,000h,007h,000h,00fh,000h,007h,000h,007h,000h,00fh,000h,00dh,000h,018h	; 1d1e  p...............
	defb 000h,00fh,01ch,000h,0c0h,000h,0c0h,000h,0e0h,000h,0c0h,000h,0c0h,000h,0c0h,000h	; 1d2e  ................
	defb 060h,087h,00bh,0ffh,092h,092h,0ffh,092h,092h,0ffh,000h,07fh,049h,030h,085h,015h	; 1d3e  `...........I0..
	defb 0feh,04ah,048h,0f8h,048h,048h,0f8h,0d0h,0f0h,020h,0c0h,007h,002h,013h,01dh,01dh	; 1d4e  .JH.HH... ......
	defb 01dh,008h,00fh,002h,006h,086h,008h,0e0h,047h,047h,0bfh,0bfh,0beh,01ch,0e0h,088h	; 1d5e  ........GG......
	defb 00ah,007h,002h,003h,00dh,01dh,01dh,018h,01fh,002h,006h,086h,008h,0e0h,047h,047h	; 1d6e  ..............GG
	defb 0bfh,0bfh,0beh,01ch,0e0h,09fh,089h,003h,0ffh,07fh,01fh,08dh,003h,0fch,0ffh,0ffh	; 1d7e  ................
	defb 08dh,003h,0ffh,03fh,00fh,08dh,0a3h,08dh,003h,03fh,0ffh,0ffh,08dh,003h,0ffh,0feh	; 1d8e  ...?.....?......
	defb 0f8h,08dh,0a3h,08dh,003h,0ffh,0fch,0f0h,08eh,001h,0ffh,08fh,001h,0ffh,090h,002h	; 1d9e  ................
	defb 0ffh,0ffh,08eh,002h,0feh,0fch,098h,004h,003h,006h,003h,003h,08ch,044h,0e0h,08ah	; 1dae  .............D..
	defb 004h,003h,003h,000h,001h,08ch,002h,0e0h,0e0h,084h,00dh,001h,000h,003h,000h,00fh	; 1dbe  ................
	defb 000h,003h,000h,00fh,000h,038h,000h,030h,083h,01eh,0e0h,000h,0e0h,000h,0e0h,000h	; 1dce  .....8.0........
	defb 0e0h,000h,0e0h,000h,070h,000h,01ch,000h,00ch,000h,000h,001h,000h,00fh,000h,003h	; 1dde  ....p...........
	defb 000h,007h,000h,01fh,000h,030h,000h,070h,083h,03fh,0e0h,000h,0e0h,000h,0e0h,000h	; 1dee  .....0.p.?......
	defb 0e0h,000h,0e0h,000h,030h,000h,018h,000h,008h,001h,000h,01fh,000h,003h,000h,003h	; 1dfe  ....0...........
	defb 000h,003h,000h,00fh,000h,01ch,000h,018h,000h,0e0h,000h,0f8h,000h,0ech,000h,0ech	; 1e0e  ................
	defb 000h,0e0h,000h,0f6h,000h,07eh,000h,002h,000h,000h,01bh,000h,01fh,000h,003h,000h	; 1e1e  .....~..........
	defb 003h,000h,007h,000h,00ch,000h,018h,000h,038h,03fh,000h,0e0h,000h,0f8h,000h,0ech	; 1e2e  ........8?......
	defb 000h,0ech,000h,0e0h,000h,07eh,000h,01ah,000h,000h,001h,000h,003h,000h,00fh,000h	; 1e3e  .....~..........
	defb 003h,000h,003h,000h,003h,000h,003h,000h,003h,000h,0e0h,000h,0f8h,000h,0ech,000h	; 1e4e  ................
	defb 0f0h,000h,0e0h,000h,060h,000h,060h,000h,060h,000h,000h,003h,000h,01bh,000h,007h	; 1e5e  ....`.`.`.......
	defb 000h,003h,000h,003h,000h,003h,000h,003h,000h,03fh,007h,000h,0f0h,000h,0ech,000h	; 1e6e  .........?......
	defb 0f8h,000h,0e0h,000h,0e0h,000h,060h,000h,060h,000h,0e0h,001h,000h,003h,000h,007h	; 1e7e  ......`.`.......
	defb 000h,003h,000h,003h,000h,003h,000h,007h,000h,00eh,000h,0e0h,000h,0f0h,000h,0f0h	; 1e8e  ................
	defb 000h,0e0h,000h,0f0h,000h,0f0h,000h,030h,000h,018h,000h,000h,003h,000h,003h,000h	; 1e9e  .......0........
	defb 007h,000h,003h,000h,003h,000h,003h,000h,006h,083h,013h,0e0h,000h,0f0h,000h,0e0h	; 1eae  ................
	defb 000h,0e0h,000h,0f0h,000h,0b0h,000h,018h,000h,038h,000h,001h,001h,001h,08dh,003h	; 1ebe  .........8......
	defb 080h,080h,080h,08ch,044h,003h,08ch,044h,0c0h,091h,00bh,0ffh,052h,012h,01fh,012h	; 1ece  ....D..D....R...
	defb 012h,01fh,00bh,00fh,004h,003h,085h,00bh,0ffh,049h,049h,0ffh,049h,049h,0ffh,000h	; 1ede  .........II.II..
	defb 0feh,092h,00ch,086h,002h,007h,004h,048h,07fh,086h,002h,0e0h,020h,048h,0feh,085h	; 1eee  .......H.... H..
	defb 00bh,003h,001h,001h,001h,003h,007h,00fh,00fh,00fh,007h,003h,085h,00bh,060h,0c0h	; 1efe  ..............`.
	defb 0c0h,0c0h,0e0h,0f0h,0f8h,0f8h,0f8h,0f0h,0e0h,085h,007h,001h,003h,007h,007h,007h	; 1f0e  ................
	defb 003h,001h,089h,007h,0e0h,0f0h,0f8h,0f8h,0f8h,0f0h,0e0h,084h,008h,007h,0e2h,0e2h	; 1f1e  ................
	defb 0fdh,0fdh,07dh,038h,007h,088h,00ah,0e0h,040h,0c0h,0b0h,0b8h,0b8h,018h,0f8h,040h	; 1f2e  ..}8....@......@
	defb 060h,086h,008h,007h,0e2h,0e2h,0fdh,0fdh,07dh,038h,007h,088h,00ah,0e0h,040h,0c8h	; 1f3e  `.......}8....@.
	defb 0b8h,0b8h,0b8h,010h,0f0h,040h,060h,086h	; 1f4e  .....@`.

; ----------------------------------------------------------------------
; DATOS previo_1f56: Otro byte que nadie lee
;   0x1f56..0x1f57  (1 bytes)
DATA_previo_1f56:
	defb 002h	; 1f56

; ----------------------------------------------------------------------
; DATOS z_kelly_izq: Comprimido: Kelly mirando a la izquierda, dibujos 00 a 5B
;   0x1f57..0x20c8  (369 bytes)
DATA_z_kelly_izq:
	defb 00bh,000h,000h,003h,005h,00fh,01fh,007h,007h,00fh,00fh,00fh,044h,001h,004h,003h	; 1f57  ............D...
	defb 000h,000h,0c0h,048h,0e0h,045h,0c0h,00ch,000h,000h,007h,00dh,007h,007h,000h,002h	; 1f67  ...H.E..........
	defb 000h,000h,018h,018h,086h,004h,0c0h,0c0h,0c0h,080h,08ah,007h,003h,007h,007h,007h	; 1f77  ................
	defb 00fh,000h,002h,089h,005h,080h,0c0h,0c0h,0c0h,0e0h,09fh,08eh,044h,001h,002h,003h	; 1f87  ............D...
	defb 001h,089h,009h,0e0h,0f0h,0f8h,0fch,07ch,0fch,0e0h,0f0h,0f8h,08dh,004h,003h,006h	; 1f97  .......|........
	defb 003h,003h,083h,002h,006h,004h,087h,003h,0e0h,0e0h,0e0h,084h,001h,080h,08ah,007h	; 1fa7  ................
	defb 001h,003h,003h,003h,007h,000h,001h,089h,005h,0c0h,0e0h,0e0h,0e0h,0f0h,09fh,085h	; 1fb7  ................
	defb 016h,003h,003h,007h,00fh,009h,009h,00fh,00fh,01fh,01fh,01fh,018h,018h,038h,000h	; 1fc7  ..............8.
	defb 0c0h,0e0h,0e0h,0f0h,0f0h,0f0h,0e0h,044h,0c0h,003h,0f0h,0f0h,010h,083h,004h,007h	; 1fd7  .......D........
	defb 00dh,007h,007h,084h,002h,016h,016h,086h,003h,0c0h,0c0h,0c0h,08bh,007h,003h,007h	; 1fe7  ................
	defb 007h,007h,00fh,000h,002h,089h,005h,080h,0c0h,0c0h,0c0h,0e0h,09fh,08eh,02ch,003h	; 1ff7  ..............,.
	defb 005h,01fh,01dh,007h,005h,007h,00fh,00fh,00fh,006h,007h,00fh,000h,000h,0c0h,0e0h	; 2007  ................
	defb 0f0h,0f0h,0f8h,038h,030h,0e0h,0f0h,0f0h,0c0h,0e0h,078h,038h,008h,000h,000h,007h	; 2017  ...80.....x8....
	defb 00dh,007h,007h,000h,002h,000h,002h,060h,062h,000h,002h,084h,003h,0c0h,0c0h,0c0h	; 2027  .......`b.......
	defb 085h,002h,0c0h,0c0h,084h,007h,003h,007h,007h,007h,00fh,000h,002h,089h,005h,080h	; 2037  ................
	defb 0c0h,0c0h,0c0h,0e0h,09fh,08eh,00bh,003h,003h,007h,00fh,007h,007h,007h,00fh,01fh	; 2047  ................
	defb 01fh,00fh,085h,014h,0c0h,0e0h,0e0h,0f0h,0f8h,0f8h,0e0h,0c0h,0c0h,0e0h,0e0h,0e0h	; 2057  ................
	defb 060h,0e0h,000h,000h,007h,00dh,007h,007h,084h,002h,018h,018h,086h,004h,0c0h,0c0h	; 2067  `...............
	defb 0c0h,080h,08ah,007h,003h,007h,007h,007h,00fh,000h,002h,089h,005h,080h,0c0h,0c0h	; 2077  ................
	defb 0c0h,0e0h,09fh,08dh,009h,001h,007h,07bh,07fh,00bh,08fh,0fbh,0ffh,001h,087h,009h	; 2087  .......{........
	defb 0e0h,0f8h,0f0h,0c0h,0e0h,0e0h,0dch,0f8h,0f8h,088h,00ah,007h,00dh,007h,006h,0c0h	; 2097  ................
	defb 084h,000h,004h,000h,004h,086h,006h,0c0h,0c0h,0c0h,000h,004h,00ch,088h,00ah,003h	; 20a7  ................
	defb 007h,007h,087h,08fh,080h,082h,080h,080h,080h,086h,005h,080h,0c0h,0c0h,0c0h,0e0h	; 20b7  ................
	defb 08bh	; 20c7

; ----------------------------------------------------------------------
; DATOS previo_20c8: Otro byte que nadie lee
;   0x20c8..0x20c9  (1 bytes)
DATA_previo_20c8:
	defb 002h	; 20c8

; ----------------------------------------------------------------------
; DATOS z_kelly_der: Comprimido: Kelly mirando a la derecha
;   0x20c9..0x223c  (371 bytes)
DATA_z_kelly_der:
	defb 003h,000h,000h,003h,048h,007h,045h,003h,00bh,000h,000h,0c0h,0a0h,0f0h,0f8h,0e0h	; 20c9  ....H.E.........
	defb 0e0h,0f0h,0f0h,0f0h,044h,080h,007h,0c0h,000h,000h,003h,003h,003h,001h,08ch,00ah	; 20d9  ....D...........
	defb 0e0h,0b0h,0e0h,0e0h,000h,040h,000h,000h,018h,018h,084h,005h,001h,003h,003h,003h	; 20e9  .....@..........
	defb 007h,08bh,007h,0c0h,0e0h,0e0h,0e0h,0f0h,000h,040h,09fh,08bh,009h,007h,00fh,01fh	; 20f9  .........@......
	defb 03fh,03eh,03fh,007h,00fh,01fh,088h,044h,080h,002h,0c0h,080h,08fh,003h,007h,007h	; 2109  ?>?....D........
	defb 007h,084h,001h,001h,088h,004h,0c0h,060h,0c0h,0c0h,083h,002h,060h,020h,089h,005h	; 2119  .......`....` ..
	defb 003h,007h,007h,007h,00fh,08bh,007h,080h,0c0h,0c0h,0c0h,0e0h,000h,080h,09fh,009h	; 2129  ................
	defb 000h,000h,003h,007h,007h,00fh,00fh,00fh,007h,044h,003h,003h,00fh,00fh,008h,083h	; 2139  .........D......
	defb 013h,0c0h,0c0h,0e0h,0f0h,090h,090h,0f0h,0f0h,0f8h,0f8h,0f8h,018h,018h,01ch,000h	; 2149  ................
	defb 000h,003h,003h,003h,08dh,004h,0e0h,0b0h,0e0h,0e0h,084h,002h,068h,068h,084h,005h	; 2159  ............hh..
	defb 001h,003h,003h,003h,007h,08bh,007h,0c0h,0e0h,0e0h,0e0h,0f0h,000h,040h,09fh,08bh	; 2169  .............@..
	defb 01eh,003h,007h,00fh,00fh,01fh,01ch,00ch,007h,00fh,00fh,003h,007h,01eh,01ch,010h	; 2179  ................
	defb 000h,000h,0c0h,0a0h,0f8h,0b8h,0e0h,0a0h,0e0h,0f0h,0f0h,0f0h,060h,0e0h,0f0h,083h	; 2189  ............`...
	defb 003h,003h,003h,003h,085h,002h,003h,003h,086h,013h,0e0h,0b0h,0e0h,0e0h,000h,040h	; 2199  ...............@
	defb 000h,040h,006h,046h,000h,040h,000h,000h,001h,003h,003h,003h,007h,08bh,007h,0c0h	; 21a9  .@.F.@..........
	defb 0e0h,0e0h,0e0h,0f0h,000h,040h,09fh,08ch,01bh,003h,007h,007h,00fh,01fh,01fh,007h	; 21b9  .....@..........
	defb 003h,003h,007h,007h,007h,006h,007h,000h,000h,0c0h,0c0h,0e0h,0f0h,0e0h,0e0h,0e0h	; 21c9  ................
	defb 0f0h,0f8h,0f8h,0f0h,085h,004h,003h,003h,003h,001h,08ch,004h,0e0h,0b0h,0e0h,0e0h	; 21d9  ................
	defb 084h,002h,018h,018h,084h,005h,001h,003h,003h,003h,007h,08bh,007h,0c0h,0e0h,0e0h	; 21e9  ................
	defb 0e0h,0f0h,000h,040h,09fh,08bh,009h,007h,01fh,00fh,003h,007h,007h,03bh,01fh,01fh	; 21f9  ...@.........;..
	defb 087h,009h,080h,0e0h,0deh,0feh,0d0h,0f1h,0dfh,0ffh,080h,088h,006h,003h,003h,003h	; 2209  ................
	defb 000h,020h,030h,08ah,00ah,0e0h,0b0h,0e0h,060h,003h,021h,000h,020h,000h,020h,084h	; 2219  . 0.....`.!. . .
	defb 005h,001h,003h,003h,003h,007h,08bh,00ah,0c0h,0e0h,0e0h,0e1h,0f1h,001h,041h,001h	; 2229  ..............A.
	defb 001h,001h,086h	; 2239

; ----------------------------------------------------------------------
; DATOS t_colores: Un color por cada ocho caracteres
;   0x223c..0x225c  (32 bytes)
DATA_t_colores:
	defb 0f7h,08fh,08fh,0fbh,072h,0feh,01eh,01eh	; 223c  ....r...
	defb 01dh,0e1h,051h,01dh,012h,012h,0e1h,0e1h	; 2244  ..Q.....
	defb 02ah,02ah,002h,002h,00eh,0e2h,0e7h,012h	; 224c  **......
	defb 078h,06ah,002h,002h,06ah,0adh,0d8h,0eah	; 2254  xj..j...

; ----------------------------------------------------------------------
; DATOS previo_225c: Otro byte que nadie lee
;   0x225c..0x225d  (1 bytes)
DATA_previo_225c:
	defb 00ah	; 225c

; ----------------------------------------------------------------------
; DATOS z_marcador: Comprimido: las dos filas del marcador, vacias
;   0x225d..0x2268  (11 bytes)
DATA_z_marcador:
	defb 001h,090h,05eh,05fh,002h,090h,090h,05eh,05fh,001h,090h	; 225d  ..^_...^_..

; ----------------------------------------------------------------------
; DATOS z_pantalla_7: Comprimido: la pantalla 7
;   0x2268..0x236a  (258 bytes)
DATA_z_pantalla_7:
	defb 007h,090h,05eh,0f2h,0c0h,0c0h,0c0h,0f1h,044h,0c0h,002h,05eh,0f2h,044h,0c0h,001h	; 2268  ..^.....D..^.D..
	defb 0f1h,048h,0c0h,02fh,05eh,0f2h,0c0h,0c0h,0c0h,090h,090h,05eh,05eh,0f2h,0c0h,0c0h	; 2278  .H./^......^^...
	defb 0f0h,0c0h,0c0h,05eh,0f2h,05eh,05eh,0c0h,0f0h,0c0h,0c0h,0f0h,0c0h,05eh,0f2h,05eh	; 2288  ...^.^^......^.^
	defb 05eh,0c0h,0c0h,0f2h,05eh,05eh,0f2h,0c0h,0c0h,090h,090h,05eh,05eh,05eh,082h,05eh	; 2298  ^...^^.....^^^.^
	defb 0e8h,0e9h,082h,046h,05eh,004h,082h,05eh,05eh,0e9h,044h,05eh,002h,082h,082h,046h	; 22a8  ...F^..^^.D^...F
	defb 05eh,002h,090h,090h,05eh,05eh,002h,090h,090h,05eh,05eh,002h,090h,090h,05eh,081h	; 22b8  ^...^^...^^...^.
	defb 005h,090h,090h,083h,083h,083h,045h,0aah,04eh,080h,00eh,000h,010h,011h,012h,000h	; 22c8  ......E.N.......
	defb 008h,008h,008h,090h,090h,0c1h,0c1h,0c1h,001h,083h,001h,002h,04eh,080h,00ah,0c1h	; 22d8  ............N...
	defb 028h,029h,02ah,0c1h,028h,029h,029h,090h,090h,048h,0c1h,047h,080h,007h,06ah,069h	; 22e8  ()*.())..H.G..ji
	defb 063h,067h,080h,080h,080h,048h,0c1h,002h,090h,090h,04dh,081h,006h,06ah,069h,068h	; 22f8  cg...H....M..jih
	defb 092h,091h,095h,04bh,081h,002h,090h,090h,04bh,080h,007h,06ah,069h,068h,092h,091h	; 2308  ...K....K..jih..
	defb 095h,094h,04ch,080h,002h,090h,090h,049h,080h,007h,06ah,069h,068h,092h,091h,095h	; 2318  ..L....I..jih...
	defb 094h,04eh,080h,002h,090h,090h,048h,080h,006h,06bh,068h,092h,091h,095h,094h,050h	; 2328  .N....H..kh....P
	defb 080h,002h,090h,090h,05eh,081h,002h,090h,090h,048h,008h,04dh,080h,047h,0aah,004h	; 2338  ....^....H.M.G..
	defb 0c1h,0c1h,090h,090h,048h,0aah,04dh,080h,083h,001h,0aah,083h,00ch,0c1h,000h,090h	; 2348  ....H.M.........
	defb 090h,00bh,009h,00ah,00bh,009h,00ah,00bh,009h,04dh,080h,047h,0aah,004h,0c1h,0c1h	; 2358  .........M.G....
	defb 090h,090h	; 2368

; ----------------------------------------------------------------------
; DATOS z_pie: Comprimido: el resto de la pantalla, con el plano del radar y
;   el pie
;   0x236a..0x239a  (48 bytes)
DATA_z_pie:
	defb 05eh,0f8h,002h,090h,090h,048h,0f9h,002h,0d9h,06ch,04ch,0ddh,001h,09eh,047h,0f9h	; 236a  ^....H...lL...G.
	defb 002h,090h,090h,048h,0f9h,002h,0dfh,06dh,04bh,0deh,002h,09fh,0deh,047h,0f9h,002h	; 237a  ...H...mK....G..
	defb 090h,090h,05eh,0a3h,04eh,090h,007h,050h,051h,070h,071h,072h,073h,074h,04ch,090h	; 238a  ..^.N..PQpqrstL.

; ----------------------------------------------------------------------
; DATOS z_pantalla_2_6: Comprimido: las pantallas 2 y 6
;   0x239a..0x248f  (245 bytes)
DATA_z_pantalla_2_6:
	defb 001h,090h,047h,0c0h,003h,05eh,05eh,05eh,045h,0c0h,003h,05eh,0c0h,0f1h,04ch,0c0h	; 239a  ..G..^^^E..^..L.
	defb 002h,090h,090h,045h,0c0h,031h,0f3h,0f0h,05eh,05eh,05eh,0c0h,0f2h,0c0h,0c0h,05eh	; 23aa  ...E.1..^^^....^
	defb 05eh,0c0h,0f0h,0c0h,0f4h,0c0h,0c0h,0f0h,05eh,0f3h,0f3h,0f0h,0f3h,05eh,05eh,090h	; 23ba  ^.......^....^^.
	defb 090h,082h,082h,0eah,05eh,082h,05eh,0ebh,05eh,05eh,05eh,082h,05eh,0eah,05eh,05eh	; 23ca  ....^.^.^^^.^.^^
	defb 05eh,082h,05eh,0e9h,05eh,0e9h,082h,044h,05eh,006h,0ebh,05eh,05eh,05eh,090h,090h	; 23da  ^.^.^..D^..^^^..
	defb 05eh,05eh,002h,090h,090h,05eh,05eh,002h,090h,090h,05eh,081h,003h,090h,090h,0aah	; 23ea  ^^...^^...^.....
	defb 045h,008h,006h,020h,0c1h,003h,004h,0c1h,021h,04dh,080h,045h,083h,009h,090h,090h	; 23fa  E.. ....!M.E....
	defb 0aah,028h,029h,029h,029h,02ah,020h,084h,001h,021h,04dh,080h,045h,0c1h,003h,090h	; 240a  .()))* ..!M.E...
	defb 090h,0aah,045h,0c1h,046h,008h,04dh,080h,045h,0c1h,002h,090h,090h,05eh,081h,002h	; 241a  ..E.F.M.E....^..
	defb 090h,090h,052h,080h,004h,02ah,0a0h,0a1h,028h,048h,080h,002h,090h,090h,052h,080h	; 242a  ..R..*..(H....R.
	defb 004h,001h,0aah,0aah,002h,048h,080h,002h,090h,090h,052h,080h,004h,001h,0aah,0aah	; 243a  .....H....R.....
	defb 002h,048h,080h,002h,090h,090h,05eh,081h,009h,090h,090h,083h,083h,020h,0c1h,0c1h	; 244a  .H....^...... ..
	defb 021h,083h,044h,0c1h,001h,0b1h,04ch,080h,085h,00fh,0c1h,090h,090h,0c1h,0c1h,0c1h	; 245a  !.D...L.........
	defb 0b1h,000h,0c1h,0c1h,0b1h,000h,0b1h,000h,0b1h,04ch,080h,00dh,0b1h,028h,029h,02ah	; 246a  .........L...()*
	defb 0b2h,0c1h,090h,090h,0c1h,0c1h,0c1h,0b1h,000h,044h,0c1h,003h,0b1h,000h,0b1h,04ch	; 247a  .........D.....L
	defb 080h,046h,0c1h,001h,090h	; 248a

; ----------------------------------------------------------------------
; DATOS z_pantalla_1_5: Comprimido: las pantallas 1 y 5
;   0x248f..0x259b  (268 bytes)
DATA_z_pantalla_1_5:
	defb 007h,090h,05eh,0f2h,0c0h,0c0h,0c0h,0f1h,044h,0c0h,002h,05eh,0f2h,044h,0c0h,001h	; 248f  ..^.....D..^.D..
	defb 0f1h,048h,0c0h,02fh,05eh,0f2h,0c0h,0c0h,0c0h,090h,090h,05eh,05eh,0f2h,0c0h,0c0h	; 249f  .H./^......^^...
	defb 0f0h,0c0h,0c0h,05eh,0f2h,05eh,05eh,0c0h,0f0h,0c0h,0c0h,0f0h,0c0h,05eh,0f2h,05eh	; 24af  ...^.^^......^.^
	defb 05eh,0c0h,0c0h,0f2h,05eh,05eh,0f2h,0c0h,0c0h,090h,090h,05eh,05eh,05eh,082h,05eh	; 24bf  ^...^^.....^^^.^
	defb 0e8h,0e9h,082h,046h,05eh,004h,082h,05eh,05eh,0e9h,044h,05eh,002h,082h,082h,046h	; 24cf  ...F^..^^.D^...F
	defb 05eh,002h,090h,090h,05eh,05eh,002h,090h,090h,05eh,05eh,002h,090h,090h,05eh,081h	; 24df  ^...^^...^^...^.
	defb 005h,090h,090h,080h,080h,080h,044h,0aah,050h,080h,044h,008h,00ch,080h,080h,080h	; 24ef  ......D.P.D.....
	defb 090h,090h,080h,080h,080h,000h,000h,0aah,000h,050h,080h,044h,0aah,008h,080h,080h	; 24ff  .........P.D....
	defb 080h,090h,090h,080h,080h,080h,044h,0aah,050h,080h,009h,009h,00ah,00bh,009h,080h	; 250f  ......D.P.......
	defb 080h,080h,090h,090h,05eh,081h,002h,090h,090h,044h,083h,045h,0aah,04ch,080h,00bh	; 251f  ....^....D.E.L..
	defb 029h,029h,029h,0aah,0aah,029h,029h,029h,0aah,090h,090h,044h,0c1h,001h,0b1h,083h	; 252f  )))..)))...D....
	defb 001h,0b2h,04ch,080h,002h,00ch,018h,083h,006h,00ch,018h,000h,0aah,090h,090h,049h	; 253f  ..L............I
	defb 0c1h,04ch,080h,00bh,0c1h,0c1h,0c1h,000h,000h,0c1h,0c1h,0c1h,0aah,090h,090h,05eh	; 254f  .L.............^
	defb 081h,002h,090h,090h,046h,080h,005h,000h,010h,011h,012h,000h,048h,080h,044h,0c1h	; 255f  ....F.......H.D.
	defb 001h,001h,046h,080h,002h,090h,090h,046h,080h,005h,0c1h,028h,029h,02ah,0c1h,048h	; 256f  ..F....F...()*.H
	defb 080h,005h,0b1h,000h,0b1h,0aah,001h,046h,080h,002h,090h,090h,046h,080h,045h,0c1h	; 257f  .......F....F.E.
	defb 048h,080h,005h,0c1h,0c1h,0b1h,0aah,001h,046h,080h,001h,090h	; 258f  H.......F...

; ----------------------------------------------------------------------
; DATOS z_pantalla_4: Comprimido: la pantalla 4
;   0x259b..0x26bd  (290 bytes)
DATA_z_pantalla_4:
	defb 001h,090h,047h,0c0h,003h,05eh,05eh,05eh,045h,0c0h,003h,05eh,0c0h,0f1h,04ch,0c0h	; 259b  ..G..^^^E..^..L.
	defb 002h,090h,090h,045h,0c0h,031h,0f3h,0f0h,05eh,05eh,05eh,0c0h,0f2h,0c0h,0c0h,05eh	; 25ab  ...E.1..^^^....^
	defb 05eh,0c0h,0f0h,0c0h,0f4h,0c0h,0c0h,0f0h,05eh,0f3h,0f3h,0f0h,0f3h,05eh,05eh,090h	; 25bb  ^.......^....^^.
	defb 090h,082h,082h,0eah,05eh,082h,05eh,0ebh,05eh,05eh,05eh,082h,05eh,0eah,05eh,05eh	; 25cb  ....^.^.^^^.^.^^
	defb 05eh,082h,05eh,0e9h,05eh,0e9h,082h,044h,05eh,006h,0ebh,05eh,05eh,05eh,090h,090h	; 25db  ^.^.^..D^..^^^..
	defb 05eh,05eh,002h,090h,090h,05eh,05eh,002h,090h,090h,05eh,081h,003h,090h,090h,080h	; 25eb  ^^...^^...^.....
	defb 08ah,047h,080h,006h,083h,020h,0c1h,0c1h,021h,083h,044h,0c1h,00fh,0b1h,0aah,090h	; 25fb  .G... ..!.D.....
	defb 090h,080h,0b1h,028h,029h,02ah,0b2h,0b1h,028h,029h,02ah,0b2h,047h,080h,00fh,0c1h	; 260b  ...()*..()*.G...
	defb 0c1h,0aah,0aah,0c1h,0c1h,0b1h,000h,0b1h,000h,0b1h,0aah,090h,090h,080h,04ah,0c1h	; 261b  ..............J.
	defb 047h,080h,004h,0c1h,0c1h,0aah,0aah,044h,0c1h,006h,0b1h,000h,0b1h,0aah,090h,090h	; 262b  G......D........
	defb 05eh,081h,002h,090h,090h,04ah,080h,003h,000h,000h,0b1h,044h,080h,003h,0b2h,000h	; 263b  ^....J.....D....
	defb 000h,04ah,080h,002h,090h,090h,04ah,080h,003h,0b1h,0aah,0b1h,044h,080h,003h,0b2h	; 264b  .J....J.....D...
	defb 0aah,0b2h,04ah,080h,002h,090h,090h,04ah,080h,003h,0b1h,0aah,0b1h,044h,080h,003h	; 265b  ..J....J.....D..
	defb 0b2h,0aah,0b2h,04ah,080h,002h,090h,090h,05eh,081h,003h,090h,090h,000h,044h,008h	; 266b  ...J....^.....D.
	defb 007h,020h,0c1h,003h,006h,007h,0c1h,021h,046h,080h,044h,083h,010h,080h,080h,080h	; 267b  . .....!F.D.....
	defb 02ah,0aah,0aah,028h,080h,090h,090h,0c1h,028h,029h,029h,02ah,020h,085h,001h,021h	; 268b  *..(....())* ..!
	defb 046h,080h,044h,0c1h,00ah,080h,080h,080h,001h,0aah,0aah,002h,080h,090h,090h,045h	; 269b  F.D............E
	defb 0c1h,047h,008h,046h,080h,044h,0c1h,008h,080h,080h,080h,001h,0aah,0aah,002h,080h	; 26ab  .G.F.D..........
	defb 001h,090h	; 26bb

; ----------------------------------------------------------------------
; DATOS z_pantalla_3: Comprimido: la pantalla 3, la del ascensor
;   0x26bd..0x2806  (329 bytes)
DATA_z_pantalla_3:
	defb 007h,090h,05eh,0f2h,0c0h,0c0h,0c0h,0f1h,044h,0c0h,002h,05eh,0f2h,044h,0c0h,001h	; 26bd  ..^.....D..^.D..
	defb 0f1h,048h,0c0h,02fh,05eh,0f2h,0c0h,0c0h,0c0h,090h,090h,05eh,05eh,0f2h,0c0h,0c0h	; 26cd  .H./^......^^...
	defb 0f0h,0c0h,0c0h,05eh,0f2h,05eh,05eh,0c0h,0f0h,0c0h,0c0h,0f0h,0c0h,05eh,0f2h,05eh	; 26dd  ...^.^^......^.^
	defb 05eh,0c0h,0c0h,0f2h,05eh,05eh,0f2h,0c0h,0c0h,090h,090h,05eh,05eh,05eh,082h,05eh	; 26ed  ^...^^.....^^^.^
	defb 0e8h,0e9h,082h,046h,05eh,004h,082h,05eh,05eh,0e9h,044h,05eh,002h,082h,082h,046h	; 26fd  ...F^..^^.D^...F
	defb 05eh,002h,090h,090h,05eh,05eh,002h,090h,090h,05eh,05eh,002h,090h,090h,05eh,081h	; 270d  ^...^^...^^...^.
	defb 002h,090h,090h,046h,080h,044h,0c1h,00dh,001h,080h,080h,080h,0c8h,0c9h,080h,080h	; 271d  ...F.D..........
	defb 080h,02ah,0aah,0aah,028h,047h,080h,002h,090h,090h,046h,080h,011h,001h,000h,001h	; 272d  .*..(G....F.....
	defb 0aah,001h,080h,080h,080h,0c8h,0c9h,080h,080h,080h,001h,0aah,0aah,002h,047h,080h	; 273d  ..............G.
	defb 002h,090h,090h,046h,080h,011h,0c1h,0c1h,001h,0aah,001h,080h,080h,080h,0cah,0cbh	; 274d  ...F............
	defb 080h,080h,080h,001h,0aah,0aah,002h,047h,080h,002h,090h,090h,05eh,081h,008h,090h	; 275d  .......G....^...
	defb 090h,0aah,0aah,0aah,083h,083h,083h,045h,0aah,015h,080h,080h,080h,0c8h,0c9h,080h	; 276d  .......E........
	defb 080h,080h,000h,010h,011h,012h,000h,029h,029h,000h,011h,012h,000h,090h,090h,083h	; 277d  .......)).......
	defb 004h,0c1h,0c1h,0c1h,0b1h,083h,019h,0b2h,080h,080h,080h,0c8h,0c9h,080h,080h,080h	; 278d  ................
	defb 0c1h,028h,029h,02ah,0c1h,00ch,018h,000h,0aah,0aah,0c1h,090h,090h,0aah,0aah,0aah	; 279d  .()*............
	defb 048h,0c1h,008h,080h,080h,080h,0cah,0cbh,080h,080h,080h,048h,0c1h,005h,0aah,0aah	; 27ad  H..........H....
	defb 0c1h,090h,090h,05eh,081h,002h,090h,090h,048h,080h,00eh,000h,000h,0b1h,080h,080h	; 27bd  ...^....H.......
	defb 080h,0c8h,0c9h,080h,080h,080h,0b2h,000h,000h,048h,080h,002h,090h,090h,048h,080h	; 27cd  .........H....H.
	defb 00eh,0b1h,0aah,0b1h,080h,080h,080h,0c8h,0c9h,080h,080h,080h,0b2h,0aah,0b2h,048h	; 27dd  ...............H
	defb 080h,002h,090h,090h,048h,080h,00eh,0b1h,0aah,0b1h,080h,080h,080h,0cah,0cbh,080h	; 27ed  ....H...........
	defb 080h,080h,0b2h,0aah,0b2h,048h,080h,001h,090h	; 27fd  .....H...

; ----------------------------------------------------------------------
; DATOS z_pantalla_0: Comprimido: la pantalla 0, la de las dos escaleras
;   0x2806..0x2920  (282 bytes)
DATA_z_pantalla_0:
	defb 001h,090h,047h,0c0h,003h,05eh,05eh,05eh,045h,0c0h,003h,05eh,0c0h,0f1h,04ch,0c0h	; 2806  ..G..^^^E..^..L.
	defb 002h,090h,090h,045h,0c0h,031h,0f3h,0f0h,05eh,05eh,05eh,0c0h,0f2h,0c0h,0c0h,05eh	; 2816  ...E.1..^^^....^
	defb 05eh,0c0h,0f0h,0c0h,0f4h,0c0h,0c0h,0f0h,05eh,0f3h,0f3h,0f0h,0f3h,05eh,05eh,090h	; 2826  ^.......^....^^.
	defb 090h,082h,082h,0eah,05eh,082h,05eh,0ebh,05eh,05eh,05eh,082h,05eh,0eah,05eh,05eh	; 2836  ....^.^.^^^.^.^^
	defb 05eh,082h,05eh,0e9h,05eh,0e9h,082h,044h,05eh,006h,0ebh,05eh,05eh,05eh,090h,090h	; 2846  ^.^.^..D^..^^^..
	defb 05eh,05eh,002h,090h,090h,04bh,05eh,004h,042h,043h,044h,045h,04fh,05eh,002h,090h	; 2856  ^^...K^.BCDEO^..
	defb 090h,04bh,081h,006h,0d5h,0d1h,0d0h,060h,064h,065h,04dh,081h,009h,090h,090h,083h	; 2866  .K.....`deM.....
	defb 083h,020h,0c1h,0c1h,021h,083h,045h,080h,007h,0d4h,0d5h,0d1h,0d0h,060h,064h,065h	; 2876  . ..!.E......`de
	defb 04bh,080h,009h,090h,090h,0c1h,0c1h,0c1h,0aah,0aah,0c1h,0c1h,047h,080h,007h,0d4h	; 2886  K...........G...
	defb 0d5h,0d1h,0d0h,060h,064h,065h,049h,080h,009h,090h,090h,0c1h,0c1h,0c1h,0aah,0aah	; 2896  ...`deI.........
	defb 0c1h,0c1h,049h,080h,006h,0d4h,0d5h,0d1h,0d0h,060h,066h,048h,080h,002h,090h,090h	; 28a6  ..I......`fH....
	defb 05eh,081h,002h,090h,090h,058h,080h,045h,0aah,003h,080h,090h,090h,058h,080h,008h	; 28b6  ^....X.E.....X..
	defb 001h,011h,011h,011h,002h,080h,090h,090h,04bh,080h,004h,062h,063h,064h,065h,049h	; 28c6  ........K..bcdeI
	defb 080h,045h,0c1h,003h,080h,090h,090h,04bh,081h,006h,0d5h,0d1h,0d0h,060h,064h,065h	; 28d6  .E.....K.....`de
	defb 04dh,081h,003h,090h,090h,0c1h,085h,046h,080h,007h,0d4h,0d5h,0d1h,0d0h,060h,064h	; 28e6  M......F......`d
	defb 065h,04bh,080h,008h,090h,090h,0c1h,0b1h,028h,029h,02ah,0b2h,048h,080h,007h,0d4h	; 28f6  eK......()*.H...
	defb 0d5h,0d1h,0d0h,060h,064h,065h,049h,080h,002h,090h,090h,046h,0c1h,04ah,080h,006h	; 2906  ...`deI....F.J..
	defb 0d4h,0d5h,0d1h,0d0h,060h,066h,048h,080h,001h,090h	; 2916  ....`fH...

; ----------------------------------------------------------------------
; DATOS previo_2920: Otro byte que nadie lee
;   0x2920..0x2921  (1 bytes)
DATA_previo_2920:
	defb 002h	; 2920

; ----------------------------------------------------------------------
; DATOS z_caracteres_1: Comprimido: los caracteres 00 a 2A del juego
;   0x2921..0x2972  (81 bytes)
DATA_z_caracteres_1:
	defb 0a8h,048h,00fh,048h,0f0h,090h,006h,0dbh,0dbh,0c3h,0dbh,0c3h,081h,092h,048h,00fh	; 2921  .H.H..........H.
	defb 002h,0ffh,0ffh,044h,018h,004h,03ch,07eh,00fh,00fh,044h,001h,004h,003h,007h,0f0h	; 2931  ...D..<~..D.....
	defb 0f0h,044h,080h,00ah,0c0h,0e0h,024h,07eh,07eh,0dbh,018h,03ch,07eh,0ffh,09fh,09fh	; 2941  .D....$~~..<~...
	defb 09ah,006h,0dbh,0dbh,0c3h,0dbh,0c3h,081h,09fh,09fh,004h,000h,003h,00fh,03fh,085h	; 2951  ..............?.
	defb 003h,0c0h,0f0h,0fch,09fh,096h,003h,003h,00fh,03fh,084h,0a4h,085h,003h,0c0h,0f0h	; 2961  .........?......
	defb 0fch	; 2971

; ----------------------------------------------------------------------
; DATOS previo_2972: Otro byte que nadie lee
;   0x2972..0x2973  (1 bytes)
DATA_previo_2972:
	defb 002h	; 2972

; ----------------------------------------------------------------------
; DATOS z_caracteres_2: Comprimido: los caracteres 3F a F9; del 2B al 3E
;   quedan los del abecedario, con las cifras
;   0x2973..0x2c3f  (716 bytes)
DATA_z_caracteres_2:
	defb 007h,000h,000h,038h,07ch,07ch,07ch,0feh,092h,002h,03fh,060h,044h,0c0h,003h,060h	; 2973  ...8|||...?`D..`
	defb 000h,0ffh,087h,005h,0c0h,070h,01ch,007h,001h,087h,003h,0c0h,070h,01ch,09fh,09fh	; 2983  .....p......p...
	defb 099h,001h,007h,087h,001h,0feh,09fh,091h,030h,008h,000h,040h,000h,003h,007h,00eh	; 2993  ........0..@....
	defb 01dh,008h,000h,002h,000h,0c0h,0e0h,070h,0b8h,01dh,01eh,017h,01eh,017h,01eh,017h	; 29a3  .......p........
	defb 01ch,0b8h,078h,0e8h,078h,0e8h,078h,0e8h,038h,000h,000h,004h,000h,023h,007h,00eh	; 29b3  ..x.x.x.8....#..
	defb 01dh,000h,000h,020h,000h,0c4h,0e0h,070h,0b8h,088h,0a8h,002h,007h,001h,087h,00ah	; 29c3  ... ...p........
	defb 0ffh,07fh,01fh,0c7h,0f1h,0fch,0ffh,000h,03fh,060h,044h,0c0h,003h,060h,000h,0ffh	; 29d3  ........?`D..`..
	defb 087h,005h,0c0h,070h,01ch,007h,001h,087h,00eh,0c0h,070h,01ch,000h,0c0h,070h,018h	; 29e3  ...p......p...p.
	defb 018h,018h,038h,070h,000h,0fch,006h,044h,003h,003h,006h,0e0h,080h,087h,005h,003h	; 29f3  ..8p...D........
	defb 00eh,038h,0e0h,080h,087h,006h,003h,00eh,038h,000h,003h,006h,044h,00ch,007h,006h	; 2a03  .8......8...D...
	defb 0ffh,000h,080h,040h,020h,0ffh,084h,006h,0ffh,000h,080h,040h,020h,0ffh,091h,01fh	; 2a13  ...@ ......@ ...
	defb 002h,006h,00eh,01ah,03eh,062h,0c2h,000h,0ffh,011h,0d5h,095h,095h,095h,0d5h,000h	; 2a23  ....>b..........
	defb 00fh,018h,033h,06ah,0cbh,088h,00bh,000h,0e0h,000h,0aeh,02ah,0aah,0aah,0aeh,083h	; 2a33  ..3j.......*....
	defb 00bh,090h,0d0h,0f0h,0b0h,090h,000h,007h,004h,004h,004h,007h,083h,00dh,080h,080h	; 2a43  ................
	defb 03bh,0aah,0bbh,002h,002h,000h,001h,001h,0b1h,0a1h,0a9h,083h,005h,077h,055h,077h	; 2a53  ;............wUw
	defb 015h,017h,083h,00dh,071h,011h,071h,011h,075h,004h,000h,000h,077h,055h,077h,015h	; 2a63  ....q.q.u...wUw.
	defb 017h,083h,005h,040h,040h,050h,070h,010h,09fh,083h,0a8h,083h,0a5h,088h,0a4h,004h	; 2a73  ...@@Pp.........
	defb 0e7h,0c3h,081h,000h,048h,040h,048h,002h,046h,040h,002h,07fh,000h,046h,002h,001h	; 2a83  ....H@H.F@...F..
	defb 0feh,09fh,09fh,083h,0a8h,008h,03fh,03fh,03eh,038h,0e3h,08fh,03fh,0ffh,084h,00fh	; 2a93  ......??>8..?...
	defb 03fh,03fh,03eh,038h,00fh,00fh,00eh,0f8h,0e3h,08fh,03fh,0ffh,0fch,0f0h,0c0h,085h	; 2aa3  ??>8......?.....
	defb 00bh,0e3h,08fh,03fh,0ffh,0fch,0f0h,0c0h,000h,0fch,0f0h,0c0h,085h,002h,0e0h,080h	; 2ab3  ...?............
	defb 085h,001h,00fh,083h,00fh,00fh,00fh,00fh,00eh,0f8h,003h,003h,0feh,0f8h,0e3h,08fh	; 2ac3  ................
	defb 03fh,0ffh,0e0h,080h,084h,004h,003h,003h,000h,000h,044h,003h,00ah,0feh,0f8h,000h	; 2ad3  ?.........D.....
	defb 0ffh,0feh,0f8h,0e3h,08fh,03fh,0ffh,085h,004h,0ffh,0feh,0f8h,0ffh,084h,006h,0ffh	; 2ae3  .....?..........
	defb 040h,080h,001h,002h,0ffh,084h,001h,0ffh,09dh,0a3h,09fh,00fh,000h,001h,007h,01fh	; 2af3  @...............
	defb 03fh,07fh,07fh,0ffh,0ffh,080h,0e0h,0f8h,0fch,0feh,0feh,0aah,09fh,091h,048h,00fh	; 2b03  ?.............H.
	defb 048h,0f0h,090h,048h,00fh,048h,0f0h,088h,030h,008h,000h,040h,000h,003h,007h,00eh	; 2b13  H..H.H..0..@....
	defb 01dh,008h,000h,002h,000h,0c0h,0e0h,070h,0b8h,01dh,01eh,017h,01eh,017h,01eh,017h	; 2b23  .......p........
	defb 01ch,0b8h,078h,0e8h,078h,0e8h,078h,0e8h,038h,000h,000h,004h,000h,023h,007h,00eh	; 2b33  ..x.x.x.8....#..
	defb 01dh,000h,000h,020h,000h,0c4h,0e0h,070h,0b8h,098h,0a8h,09fh,091h,01fh,03eh,09eh	; 2b43  ... ...p......>.
	defb 0ceh,0e6h,0f2h,0f8h,0fch,0feh,07ch,079h,073h,067h,04fh,01fh,03fh,07fh,03eh,09eh	; 2b53  ......|ysgO.?.>.
	defb 0ceh,0e6h,0f2h,0f8h,0fch,000h,07ch,079h,073h,067h,04fh,01fh,03fh,09fh,086h,00ch	; 2b63  ......|ysgO.?...
	defb 0fch,0fch,07ch,01ch,0fch,0fch,07ch,01ch,0c7h,0f1h,0fch,0ffh,083h,007h,0f0h,0f0h	; 2b73  ..|...|.........
	defb 0f0h,070h,01fh,007h,001h,085h,004h,0f0h,03fh,00fh,003h,085h,012h,0c7h,0f1h,0fch	; 2b83  .p......?.......
	defb 0ffh,03fh,00fh,003h,000h,0f0h,0f0h,070h,01fh,0c7h,0f1h,0fch,0ffh,000h,000h,044h	; 2b93  .?.....p.......D
	defb 0c0h,002h,07fh,01fh,088h,002h,0ffh,001h,083h,005h,0ffh,000h,000h,007h,001h,084h	; 2ba3  ................
	defb 044h,0c0h,006h,07fh,01fh,0c7h,0f1h,0fch,0ffh,085h,004h,0ffh,07fh,01fh,0ffh,084h	; 2bb3  D...............
	defb 001h,0ffh,084h,001h,0ffh,084h,005h,0ffh,000h,000h,0ffh,001h,083h,03fh,0ffh,0f8h	; 2bc3  .............?..
	defb 078h,038h,098h,0c8h,0e0h,0f0h,0f8h,01fh,01eh,01ch,019h,013h,007h,00fh,01fh,0f8h	; 2bd3  x8..............
	defb 078h,038h,098h,0c8h,0e0h,0f0h,000h,01fh,01eh,01ch,019h,013h,007h,00fh,000h,0e0h	; 2be3  x8..............
	defb 0e0h,0e0h,060h,020h,080h,0c0h,0e0h,007h,007h,007h,006h,004h,001h,003h,007h,0e0h	; 2bf3  ..` ............
	defb 0e0h,0e0h,060h,020h,080h,0c0h,000h,007h,007h,007h,006h,004h,001h,002h,003h,000h	; 2c03  ..` ............
	defb 048h,007h,0a4h,008h,0e7h,0c3h,081h,000h,0ffh,03fh,00fh,003h,084h,048h,007h,09fh	; 2c13  H........?...H..
	defb 001h,000h,048h,070h,044h,020h,044h,070h,004h,000h,0c0h,0f0h,0fch,0a4h,004h,000h	; 2c23  ..HpD Dp........
	defb 003h,00fh,03fh,0a4h,084h,004h,018h,03ch,07eh,0ffh,09bh,0adh	; 2c33  ..?....<~...

; ----------------------------------------------------------------------
; DATOS previo_2c3f: Otro byte que nadie lee, aqui un 0x10
;   0x2c3f..0x2c40  (1 bytes)
DATA_previo_2c3f:
	defb 010h	; 2c3f

; ----------------------------------------------------------------------
; DATOS z_bombillas: Comprimido: las bombillas del titulo
;   0x2c40..0x2c60  (32 bytes)
DATA_z_bombillas:
	defb 002h,000h,03ch,044h,07eh,001h,03ch,09fh,09bh,001h,03ch,044h,07eh,001h,03ch,09fh	; 2c40  ..<D~.<...<D~.<.
	defb 09bh,001h,03ch,044h,07eh,001h,03ch,09fh,09bh,001h,03ch,044h,07eh,002h,03ch,000h	; 2c50  ..<D~.<...<D~.<.

; ----------------------------------------------------------------------
; DATOS previo_2c60: Otro byte que nadie lee
;   0x2c60..0x2c61  (1 bytes)
DATA_previo_2c60:
	defb 010h	; 2c60

; ----------------------------------------------------------------------
; DATOS z_letras: Comprimido: las letras grandes del titulo
;   0x2c61..0x2d95  (308 bytes)
DATA_z_letras:
	defb 013h,0feh,038h,038h,038h,039h,03bh,03eh,0ffh,03fh,00ch,018h,070h,0c0h,000h,000h	; 2c61  ..8889;>.?..p...
	defb 080h,03fh,03bh,039h,044h,038h,00ah,0feh,000h,080h,0c0h,0e0h,070h,038h,01ch,03fh	; 2c71  .?;9D8......p8.?
	defb 07fh,046h,038h,009h,07fh,0feh,006h,002h,000h,010h,010h,030h,0e0h,047h,038h,01bh	; 2c81  .F8........0.G8.
	defb 0ffh,030h,010h,010h,000h,000h,001h,003h,0ffh,07ch,018h,00ch,006h,003h,001h,001h	; 2c91  .0.......|......
	defb 007h,03fh,00eh,01ch,038h,0f0h,0c0h,0c0h,0f0h,009h,005h,045h,001h,003h,003h,0c8h	; 2ca1  .?..8......E....
	defb 0d0h,045h,0c0h,011h,0e0h,007h,01eh,038h,070h,070h,078h,03fh,00fh,0e0h,038h,00ch	; 2cb1  .E.....8ppx?..8.
	defb 03eh,000h,000h,0f0h,0fch,084h,005h,0feh,030h,01ch,007h,01eh,044h,007h,005h,00eh	; 2cc1  >.......0...D...
	defb 03ch,0f0h,0ffh,083h,045h,003h,003h,00fh,0feh,082h,045h,080h,003h,0e0h,013h,00bh	; 2cd1  <...E.....E.....
	defb 045h,003h,003h,00fh,090h,0a0h,045h,080h,02ah,0e0h,003h,00eh,038h,030h,070h,070h	; 2ce1  E.....E.*...80pp
	defb 070h,0fch,0c0h,070h,01ch,00ch,00eh,00eh,00eh,01fh,070h,070h,070h,030h,030h,038h	; 2cf1  p..p......ppp008
	defb 00eh,003h,00eh,00eh,00eh,00ch,00ch,01ch,070h,0c0h,0f8h,03ch,03eh,03eh,03ah,03bh	; 2d01  ........p..<>>:;
	defb 039h,0fbh,03fh,046h,01ch,001h,09fh,047h,038h,02ah,0feh,09ch,0dch,05ch,05ch,07ch	; 2d11  9.?F...G8*...\\|
	defb 03ch,01ch,01fh,007h,001h,001h,003h,003h,003h,007h,03eh,0c0h,0c0h,060h,060h,060h	; 2d21  <.........>..```
	defb 070h,070h,03fh,046h,02eh,00fh,00ch,01ch,018h,018h,0fch,038h,038h,0fch,01ch,01ch	; 2d31  pp?F.......88...
	defb 00eh,00eh,01fh,0ffh,046h,038h,009h,0ffh,0f0h,03ch,01eh,00eh,00eh,01eh,03ch,0f0h	; 2d41  ....F8...<....<.
	defb 047h,038h,001h,0feh,088h,001h,07fh,046h,01ch,00bh,07fh,0f0h,03ch,01eh,01eh,01eh	; 2d51  G8.....F....<...
	defb 03eh,07ch,0f8h,09ch,05ch,045h,01ch,009h,07fh,060h,030h,030h,018h,018h,00ch,00ch	; 2d61  >|..\E...`00....
	defb 03fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh	; 2d71  ?...............
	defb 09fh,09fh,09fh,09fh,09fh,09fh,09fh,09eh,004h,01fh,004h,004h,004h,084h,004h,044h	; 2d81  ...............D
	defb 06ch,054h,054h,084h	; 2d91

; ----------------------------------------------------------------------
; DATOS z_titulo: Comprimido: la pantalla del titulo
;   0x2d95..0x2ed8  (323 bytes)
DATA_z_titulo:
	defb 07fh,020h,023h,020h,020h,000h,008h,010h,018h,000h,008h,010h,018h,000h,008h,010h	; 2d95  . #  ...........
	defb 018h,000h,008h,010h,018h,000h,008h,010h,018h,000h,008h,010h,018h,000h,008h,010h	; 2da5  ................
	defb 018h,000h,008h,020h,020h,018h,05ch,0e0h,004h,010h,020h,020h,010h,05ch,0e0h,004h	; 2db5  ...  .\...  .\..
	defb 018h,020h,020h,008h,05ch,0e0h,004h,000h,020h,020h,000h,046h,0e0h,010h,060h,061h	; 2dc5  .  .\...  .F..`a
	defb 064h,065h,068h,069h,06ch,06dh,070h,071h,074h,075h,078h,079h,064h,065h,046h,0e0h	; 2dd5  dehilmpqtuxydeF.
	defb 004h,008h,020h,020h,018h,046h,0e0h,010h,062h,063h,066h,067h,06ah,06bh,06eh,06fh	; 2de5  ..  .F..bcfgjkno
	defb 072h,073h,076h,077h,07ah,07bh,066h,067h,046h,0e0h,004h,010h,020h,020h,010h,05ch	; 2df5  rsvwz{fgF...  .\
	defb 0e0h,004h,018h,020h,020h,008h,048h,0e0h,00eh,060h,061h,07ch,07dh,080h,081h,064h	; 2e05  ...  .H..`a|}..d
	defb 065h,084h,085h,06ch,06dh,0e1h,0e2h,046h,0e0h,004h,000h,020h,020h,000h,048h,0e0h	; 2e15  e..lm..F...  .H.
	defb 00ch,062h,063h,07eh,07fh,082h,083h,066h,067h,086h,087h,06eh,06fh,048h,0e0h,004h	; 2e25  .bc~...fg..noH..
	defb 008h,020h,020h,018h,05ch,0e0h,004h,010h,020h,020h,010h,05ch,0e0h,004h,018h,020h	; 2e35  .  .\...  .\... 
	defb 020h,008h,046h,0e0h,010h,042h,059h,0e0h,047h,041h,052h,052h,059h,0e0h,04bh,049h	; 2e45   .F..BY.GARRY.KI
	defb 054h,043h,048h,045h,04eh,046h,0e0h,004h,000h,020h,020h,000h,05ch,0e0h,004h,008h	; 2e55  TCHENF...  .\...
	defb 020h,020h,018h,05ch,0e0h,004h,010h,020h,020h,010h,044h,0e0h,014h,043h,04fh,050h	; 2e65    .\...  .D..COP
	defb 059h,052h,049h,047h,048h,054h,0e0h,0e0h,031h,039h,038h,033h,02ch,031h,039h,038h	; 2e75  YRIGHT..1983,198
	defb 034h,044h,0e0h,004h,018h,020h,020h,008h,05ch,0e0h,004h,000h,020h,020h,000h,049h	; 2e85  4D...  .\...  .I
	defb 0e0h,00ah,041h,043h,054h,049h,056h,049h,053h,049h,04fh,04eh,049h,0e0h,004h,008h	; 2e95  ..ACTIVISIONI...
	defb 020h,020h,018h,05ch,0e0h,004h,010h,020h,020h,010h,05ch,0e0h,021h,018h,020h,020h	; 2ea5    .\...  .\.!.  
	defb 008h,000h,018h,010h,008h,000h,018h,010h,008h,000h,018h,010h,008h,000h,018h,010h	; 2eb5  ................
	defb 008h,000h,018h,010h,008h,000h,018h,010h,008h,000h,018h,010h,008h,000h,07fh,020h	; 2ec5  ............... 
	defb 002h,020h,020h	; 2ed5

; ----------------------------------------------------------------------
; DATOS t_colores_titulo: Los 32 colores del titulo
;   0x2ed8..0x2ef8  (32 bytes)
DATA_t_colores_titulo:
	defb 0f1h,0f1h,011h,011h,0f1h,01fh,01fh,01fh	; 2ed8  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; 2ee0  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; 2ee8  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,000h	; 2ef0  ........

; ----------------------------------------------------------------------
; DATOS g_abecedario: Los caracteres 20 a 59 (del espacio a la Y), ocho bytes
;   cada uno
;   0x2ef8..0x30c8  (464 bytes)
DATA_g_abecedario:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2ef8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f00  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f08  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f10  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f18  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f20  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f28  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f30  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f38  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f40  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f48  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f50  ........
	defb 000h,000h,000h,000h,020h,020h,040h,000h	; 2f58  ....  @.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2f60  ........
	defb 000h,000h,000h,000h,000h,000h,020h,000h	; 2f68  ...... .
	defb 000h,008h,010h,020h,040h,080h,000h,000h	; 2f70  ... @...
	defb 070h,088h,098h,0a8h,0c8h,088h,070h,000h	; 2f78  p.....p.
	defb 020h,060h,020h,020h,020h,020h,070h,000h	; 2f80   `    p.
	defb 070h,088h,008h,030h,040h,080h,0f8h,000h	; 2f88  p..0@...
	defb 0f8h,008h,010h,030h,008h,088h,070h,000h	; 2f90  ...0..p.
	defb 010h,030h,050h,090h,0f8h,010h,010h,000h	; 2f98  .0P.....
	defb 0f8h,080h,0f0h,008h,008h,088h,070h,000h	; 2fa0  ......p.
	defb 038h,040h,080h,0f0h,088h,088h,070h,000h	; 2fa8  8@....p.
	defb 0f8h,008h,010h,020h,040h,040h,040h,000h	; 2fb0  ... @@@.
	defb 070h,088h,088h,070h,088h,088h,070h,000h	; 2fb8  p..p..p.
	defb 070h,088h,088h,078h,008h,010h,0e0h,000h	; 2fc0  p..x....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2fc8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2fd0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2fd8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2fe0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2fe8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2ff0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2ff8  ........
	defb 020h,050h,088h,088h,0f8h,088h,088h,000h	; 3000   P......
	defb 0f0h,088h,088h,0f0h,088h,088h,0f0h,000h	; 3008  ........
	defb 070h,088h,080h,080h,080h,088h,070h,000h	; 3010  p.....p.
	defb 0f0h,088h,088h,088h,088h,088h,0f0h,000h	; 3018  ........
	defb 0f8h,080h,080h,0f0h,080h,080h,0f8h,000h	; 3020  ........
	defb 0f8h,080h,080h,0f0h,080h,080h,080h,000h	; 3028  ........
	defb 078h,080h,080h,080h,098h,088h,078h,000h	; 3030  x.....x.
	defb 088h,088h,088h,0f8h,088h,088h,088h,000h	; 3038  ........
	defb 070h,020h,020h,020h,020h,020h,070h,000h	; 3040  p     p.
	defb 008h,008h,008h,008h,008h,088h,070h,000h	; 3048  ......p.
	defb 088h,090h,0a0h,0c0h,0a0h,090h,088h,000h	; 3050  ........
	defb 080h,080h,080h,080h,080h,080h,0f8h,000h	; 3058  ........
	defb 088h,0d8h,0a8h,0a8h,088h,088h,088h,000h	; 3060  ........
	defb 088h,088h,0c8h,0a8h,098h,088h,088h,000h	; 3068  ........
	defb 070h,088h,088h,088h,088h,088h,070h,000h	; 3070  p.....p.
	defb 0f0h,088h,088h,0f0h,080h,080h,080h,000h	; 3078  ........
	defb 070h,088h,088h,088h,0a8h,090h,068h,000h	; 3080  p.....h.
	defb 0f0h,088h,088h,0f0h,0a0h,090h,088h,000h	; 3088  ........
	defb 070h,088h,080h,070h,008h,088h,070h,000h	; 3090  p..p..p.
	defb 0f8h,020h,020h,020h,020h,020h,020h,000h	; 3098  .      .
	defb 088h,088h,088h,088h,088h,088h,070h,000h	; 30a0  ......p.
	defb 088h,088h,088h,088h,088h,050h,020h,000h	; 30a8  .....P .
	defb 088h,088h,088h,0a8h,0a8h,0d8h,088h,000h	; 30b0  ........
	defb 088h,088h,050h,020h,050h,088h,088h,000h	; 30b8  ..P P...
	defb 088h,088h,050h,020h,020h,020h,020h,000h	; 30c0  ..P    .

; ----------------------------------------------------------------------
; DATOS g_zeta: La Z: 0x00E9 copia hasta la Y y ningun texto la usa
;   0x30c8..0x30d0  (8 bytes)
DATA_g_zeta:
	defb 0f8h,008h,010h,020h,040h,080h,0f8h,000h	; 30c8  ... @...

; ----------------------------------------------------------------------
; DATOS t_sonidos: Los 18 sonidos: donde estan sus notas y en que canal suenan
;   0x30d0..0x3118  (72 bytes)
DATA_t_sonidos:
	defw 03118h,0e00dh	; 30d0  -> DATA_s_paso_1 0xe00d
	defw 03118h,0e02bh	; 30d4  -> DATA_s_paso_1 0xe02b
	defw 0311dh,0e02bh	; 30d8  -> DATA_s_paso_2 0xe02b
	defw 03122h,0e00dh	; 30dc  -> DATA_s_botin_a 0xe00d
	defw 03133h,0e017h	; 30e0  -> DATA_s_botin_b 0xe017
	defw 03145h,0e00dh	; 30e4  -> DATA_s_golpe 0xe00d
	defw 03176h,0e00dh	; 30e8  -> DATA_s_vida_a 0xe00d
	defw 0319ch,0e017h	; 30ec  -> DATA_s_vida_b 0xe017
	defw 031b0h,0e021h	; 30f0  -> DATA_s_vida_c 0xe021
	defw 0323fh,0e00dh	; 30f4  -> DATA_s_atrapado_a 0xe00d
	defw 032f0h,0e017h	; 30f8  -> DATA_s_atrapado_b 0xe017
	defw 03327h,0e021h	; 30fc  -> DATA_s_atrapado_c 0xe021
	defw 03344h,0e021h	; 3100  -> DATA_s_salto 0xe021
	defw 03365h,0e02bh	; 3104  -> DATA_s_vacio 0xe02b
	defw 03366h,0e017h	; 3108  -> DATA_s_campana 0xe017
	defw 0321ah,0e00dh	; 310c  -> DATA_s_titulo_a 0xe00d
	defw 032ddh,0e017h	; 3110  -> DATA_s_titulo_b 0xe017
	defw 0330eh,0e021h	; 3114  -> DATA_s_titulo_c 0xe021

; ----------------------------------------------------------------------
; DATOS s_paso_1: Sonidos 1 y 2: un pie. El 1 no lo pide nadie
;   0x3118..0x311d  (5 bytes)
DATA_s_paso_1:
	defb 000h,018h,025h,001h,010h	; 3118

; ----------------------------------------------------------------------
; DATOS s_paso_2: Sonido 3: el otro pie
;   0x311d..0x3122  (5 bytes)
DATA_s_paso_2:
	defb 000h,01fh,026h,001h,010h	; 311d

; ----------------------------------------------------------------------
; DATOS s_botin_a: Sonido 4: al coger un maletin o una bolsa
;   0x3122..0x3133  (17 bytes)
DATA_s_botin_a:
	defb 080h,06ah,000h,003h	; 3122
	defb 080h,054h,010h,003h	; 3126
	defb 080h,046h,020h,003h	; 312a
	defb 080h,03ah,030h,003h	; 312e
	defb 010h	; 3132

; ----------------------------------------------------------------------
; DATOS s_botin_b: Sonido 5: suena a la vez
;   0x3133..0x3145  (18 bytes)
DATA_s_botin_b:
	defb 022h	; 3133
	defb 040h,076h,010h,003h	; 3134
	defb 040h,08ch,020h,003h	; 3138
	defb 040h,0a8h,030h,003h	; 313c
	defb 040h,0d4h,040h,003h	; 3140
	defb 010h	; 3144

; ----------------------------------------------------------------------
; DATOS s_golpe: Sonido 6: el golpe
;   0x3145..0x3176  (49 bytes)
DATA_s_golpe:
	defb 040h,0d4h,000h,004h	; 3145
	defb 040h,0a6h,031h,004h	; 3149
	defb 040h,04eh,083h,004h	; 314d
	defb 040h,0d4h,000h,004h	; 3151
	defb 040h,0a6h,031h,004h	; 3155
	defb 040h,04eh,083h,004h	; 3159
	defb 040h,0d4h,030h,004h	; 315d
	defb 040h,0a6h,081h,004h	; 3161
	defb 040h,04eh,0c3h,004h	; 3165
	defb 040h,0d4h,080h,004h	; 3169
	defb 040h,0a6h,0c1h,004h	; 316d
	defb 040h,04eh,0c3h,004h	; 3171
	defb 010h	; 3175

; ----------------------------------------------------------------------
; DATOS s_vida_a: Sonido 7: se pierde una vida, primera voz
;   0x3176..0x319c  (38 bytes)
DATA_s_vida_a:
	defb 040h,054h,010h,01eh	; 3176
	defb 02ah,040h,054h,010h	; 317a
	defb 00ah,040h,058h,020h	; 317e
	defb 00ah,040h,05eh,020h	; 3182
	defb 00ah,040h,06ah,020h	; 3186
	defb 00ah,040h,054h,010h	; 318a
	defb 00ah,040h,06ah,020h	; 318e
	defb 00ah,040h,05eh,010h	; 3192
	defb 014h,040h,06ah,010h	; 3196
	defb 028h,010h	; 319a

; ----------------------------------------------------------------------
; DATOS s_vida_b: Sonido 8: segunda voz
;   0x319c..0x31b0  (20 bytes)
DATA_s_vida_b:
	defb 080h,062h,010h,01eh	; 319c
	defb 02ah,080h,06ah,010h	; 31a0
	defb 014h,034h,080h,09eh	; 31a4
	defb 010h,014h,034h,080h	; 31a8
	defb 0a8h,010h,028h,010h	; 31ac

; ----------------------------------------------------------------------
; DATOS s_vida_c: Sonido 9: tercera voz
;   0x31b0..0x321a  (106 bytes)
DATA_s_vida_c:
	defb 0c0h,08ch,010h,01eh	; 31b0
	defb 02ah,0c0h,094h,010h	; 31b4
	defb 014h,0c0h,0fch,000h	; 31b8
	defb 014h,0c0h,01ah,011h	; 31bc
	defb 014h,0c0h,0e0h,010h	; 31c0
	defb 014h,0c0h,0d4h,000h	; 31c4
	defb 014h,0c0h,0d4h,000h	; 31c8
	defb 010h,0c0h,0f4h,000h	; 31cc
	defb 001h,0c0h,014h,001h	; 31d0
	defb 001h,0c0h,034h,001h	; 31d4
	defb 001h,0c0h,054h,001h	; 31d8
	defb 001h,0c0h,074h,001h	; 31dc
	defb 001h,0c0h,094h,001h	; 31e0
	defb 001h,0c0h,0b4h,001h	; 31e4
	defb 001h,0c0h,0d4h,001h	; 31e8
	defb 001h,0c0h,0f4h,001h	; 31ec
	defb 001h,0c0h,014h,002h	; 31f0
	defb 001h,0c0h,034h,002h	; 31f4
	defb 001h,0c0h,054h,002h	; 31f8
	defb 001h,0c0h,074h,002h	; 31fc
	defb 001h,0c0h,094h,002h	; 3200
	defb 001h,0c0h,0b4h,002h	; 3204
	defb 001h,0c0h,0d4h,002h	; 3208
	defb 001h,0c0h,0f4h,002h	; 320c
	defb 001h,0c0h,014h,003h	; 3210
	defb 001h,0c0h,04eh,003h	; 3214
	defb 014h,010h	; 3218

; ----------------------------------------------------------------------
; DATOS s_titulo_a: Sonido 16: la musica del titulo; al acabar sigue en la de
;   atrapar al ladron
;   0x321a..0x323f  (37 bytes)
DATA_s_titulo_a:
	defb 040h,054h,010h,01eh	; 321a
	defb 02ah,040h,054h,010h	; 321e
	defb 00ah,040h,058h,020h	; 3222
	defb 00ah,040h,05eh,020h	; 3226
	defb 00ah,040h,06ah,020h	; 322a
	defb 00ah,040h,054h,010h	; 322e
	defb 00ah,040h,06ah,020h	; 3232
	defb 00ah,040h,05eh,010h	; 3236
	defb 014h,040h,06ah,010h	; 323a
	defb 014h	; 323e

; ----------------------------------------------------------------------
; DATOS s_atrapado_a: Sonido 10: ladron atrapado, primera voz, y el final de
;   la del titulo
;   0x323f..0x32dd  (158 bytes)
DATA_s_atrapado_a:
	defb 040h,08ch,010h,00ah	; 323f
	defb 040h,084h,010h,00ah	; 3243
	defb 040h,07eh,010h,00ah	; 3247
	defb 040h,08ch,010h,00ah	; 324b
	defb 040h,084h,010h,00ah	; 324f
	defb 040h,07eh,010h,00ah	; 3253
	defb 040h,08ch,010h,00ah	; 3257
	defb 040h,084h,010h,00ah	; 325b
	defb 040h,054h,010h,00ah	; 325f
	defb 040h,06ah,020h,00ah	; 3263
	defb 040h,05eh,010h,014h	; 3267
	defb 040h,06ah,010h,014h	; 326b
	defb 040h,04eh,013h,010h	; 326f
	defb 040h,04eh,013h,001h	; 3273
	defb 040h,032h,013h,001h	; 3277
	defb 040h,016h,013h,001h	; 327b
	defb 040h,0fah,012h,001h	; 327f
	defb 040h,0deh,012h,001h	; 3283
	defb 040h,0c2h,012h,001h	; 3287
	defb 040h,0a6h,012h,001h	; 328b
	defb 040h,08ah,012h,001h	; 328f
	defb 040h,06eh,012h,001h	; 3293
	defb 040h,052h,012h,001h	; 3297
	defb 040h,036h,012h,001h	; 329b
	defb 040h,01ah,012h,001h	; 329f
	defb 040h,0feh,011h,001h	; 32a3
	defb 040h,0e2h,011h,001h	; 32a7
	defb 040h,0c6h,011h,001h	; 32ab
	defb 040h,0aah,011h,001h	; 32af
	defb 040h,08eh,011h,001h	; 32b3
	defb 040h,072h,011h,001h	; 32b7
	defb 040h,056h,011h,001h	; 32bb
	defb 040h,03ah,011h,001h	; 32bf
	defb 040h,01eh,011h,001h	; 32c3
	defb 040h,002h,011h,001h	; 32c7
	defb 040h,0e6h,010h,001h	; 32cb
	defb 040h,0cah,010h,001h	; 32cf
	defb 040h,0aeh,010h,001h	; 32d3
	defb 040h,092h,010h,001h	; 32d7
	defb 02ah,010h	; 32db

; ----------------------------------------------------------------------
; DATOS s_titulo_b: Sonido 17: segunda voz del titulo, que sigue en la de
;   abajo
;   0x32dd..0x32f0  (19 bytes)
DATA_s_titulo_b:
	defb 080h,062h,010h,01eh	; 32dd
	defb 02ah,080h,06ah,010h	; 32e1
	defb 014h,034h,080h,09eh	; 32e5
	defb 010h,014h,034h,080h	; 32e9
	defb 0a8h,010h,028h	; 32ed

; ----------------------------------------------------------------------
; DATOS s_atrapado_b: Sonido 11: segunda voz
;   0x32f0..0x330e  (30 bytes)
DATA_s_atrapado_b:
	defb 080h,0a8h,010h,014h	; 32f0
	defb 080h,0a8h,030h,014h	; 32f4
	defb 080h,094h,010h,014h	; 32f8
	defb 080h,094h,030h,014h	; 32fc
	defb 080h,09eh,010h,00ah	; 3300
	defb 02ah,080h,09eh,010h	; 3304
	defb 014h,080h,0a8h,010h	; 3308
	defb 028h,010h	; 330c

; ----------------------------------------------------------------------
; DATOS s_titulo_c: Sonido 18: tercera voz del titulo, que sigue en la de
;   abajo
;   0x330e..0x3327  (25 bytes)
DATA_s_titulo_c:
	defb 0c0h,08ch,010h,01eh	; 330e
	defb 02ah,0c0h,094h,010h	; 3312
	defb 014h,0c0h,0fch,000h	; 3316
	defb 014h,0c0h,01ah,011h	; 331a
	defb 014h,0c0h,0e0h,010h	; 331e
	defb 014h,0c0h,0d4h,000h	; 3322
	defb 028h	; 3326

; ----------------------------------------------------------------------
; DATOS s_atrapado_c: Sonido 12: tercera voz
;   0x3327..0x3344  (29 bytes)
DATA_s_atrapado_c:
	defb 0c0h,0c8h,010h,014h	; 3327
	defb 0c0h,0c8h,030h,014h	; 332b
	defb 0c0h,0d4h,010h,014h	; 332f
	defb 0c0h,0d4h,030h,014h	; 3333
	defb 0c0h,01ah,011h,014h	; 3337
	defb 0c0h,0e0h,010h,014h	; 333b
	defb 0c0h,0d4h,010h,028h	; 333f
	defb 010h	; 3343

; ----------------------------------------------------------------------
; DATOS s_salto: Sonido 13: el salto
;   0x3344..0x3365  (33 bytes)
DATA_s_salto:
	defb 040h,0d4h,010h,003h	; 3344
	defb 040h,0c8h,010h,003h	; 3348
	defb 040h,0bch,010h,003h	; 334c
	defb 040h,0b2h,010h,003h	; 3350
	defb 040h,0bch,010h,003h	; 3354
	defb 040h,0c8h,010h,003h	; 3358
	defb 040h,0bch,010h,003h	; 335c
	defb 040h,0d4h,010h,003h	; 3360
	defb 010h	; 3364

; ----------------------------------------------------------------------
; DATOS s_vacio: Sonido 14: solo el fin; no lo pide nadie
;   0x3365..0x3366  (1 bytes)
DATA_s_vacio:
	defb 010h	; 3365

; ----------------------------------------------------------------------
; DATOS s_campana: Sonido 15: la campanilla del ascensor y la cuenta del
;   tiempo que sobra
;   0x3366..0x336c  (6 bytes)
DATA_s_campana:
	defb 021h	; 3366
	defb 040h,06ah,000h,003h	; 3367
	defb 010h	; 336b

; ----------------------------------------------------------------------
; DATOS libre_336c: 3.220 bytes a FF
;   0x336c..0x4000  (3220 bytes)
DATA_libre_336c:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 336c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 337c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 338c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 339c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 33ac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 33bc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 33cc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 33dc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 33ec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 33fc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 340c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 341c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 342c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 343c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 344c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 345c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 346c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 347c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 348c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 349c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 34ac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 34bc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 34cc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 34dc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 34ec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 34fc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 350c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 351c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 352c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 353c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 354c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 355c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 356c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 357c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 358c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 359c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 35ac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 35bc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 35cc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 35dc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 35ec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 35fc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 360c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 361c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 362c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 363c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 364c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 365c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 366c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 367c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 368c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 369c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 36ac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 36bc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 36cc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 36dc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 36ec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 36fc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 370c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 371c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 372c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 373c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 374c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 375c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 376c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 377c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 378c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 379c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 37ac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 37bc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 37cc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 37dc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 37ec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 37fc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 380c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 381c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 382c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 383c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 384c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 385c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 386c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 387c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 388c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 389c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 38ac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 38bc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 38cc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 38dc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 38ec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 38fc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 390c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 391c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 392c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 393c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 394c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 395c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 396c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 397c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 398c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 399c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 39ac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 39bc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 39cc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 39dc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 39ec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 39fc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3a0c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3a1c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3a2c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3a3c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3a4c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3a5c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3a6c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3a7c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3a8c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3a9c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3aac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3abc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3acc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3adc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3aec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3afc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3b0c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3b1c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3b2c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3b3c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3b4c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3b5c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3b6c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3b7c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3b8c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3b9c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3bac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3bbc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3bcc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3bdc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3bec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3bfc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3c0c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3c1c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3c2c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3c3c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3c4c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3c5c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3c6c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3c7c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3c8c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3c9c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3cac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3cbc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3ccc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3cdc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3cec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3cfc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3d0c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3d1c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3d2c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3d3c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3d4c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3d5c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3d6c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3d7c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3d8c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3d9c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3dac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3dbc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3dcc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3ddc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3dec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3dfc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3e0c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3e1c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3e2c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3e3c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3e4c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3e5c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3e6c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3e7c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3e8c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3e9c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3eac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3ebc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3ecc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3edc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3eec  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3efc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3f0c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3f1c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3f2c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3f3c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3f4c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3f5c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3f6c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3f7c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3f8c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3f9c  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3fac  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3fbc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3fcc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3fdc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 3fec  ................
	defb 0ffh,0ffh,0ffh,0ffh	; 3ffc

; ----------------------------------------------------------------------
; ESPEJO 0x4000..0x8000  (16384 bytes): Los mismos 16 KB otra vez: el volcado mide 32
; ----------------------------------------------------------------------
	org 0x08000
