; ============================================================
;  Smart Blind Stick - main logic in AVR Assembly (ATmega328P)
;  Arduino Uno R3 @ 16 MHz
;
;  Pins:  Trig  = D9 = PB1 (output)
;         Echo  = D8 = PB0 (input)
;         Buzzer= D7 = PD7 (output)
;
;  Timer1 runs free at clk/8 -> 1 tick = 0.5 us
;  distance(cm) = echo_width_us / 58 = ticks / 116
;
;  Functions callable from C/C++ (.ino):
;     void     bs_init(void);
;     uint16_t bs_measure(void);   // cm, 0xFFFF = no echo
;     uint16_t bs_step(void);      // measure + decide + beep, returns cm
; ============================================================
#include <avr/io.h>

#define TRIG_BIT    1       // PB1
#define ECHO_BIT    0       // PB0
#define BUZ_BIT     7       // PD7
#define THRESHOLD   100     // cm  (alert if <= 100)
#define NEAR_LIMIT  50      // cm  (faster beeping below this)

.section .text

; ---------------- init ----------------
.global bs_init
bs_init:
    sbi  _SFR_IO_ADDR(DDRB), TRIG_BIT     ; Trig output
    cbi  _SFR_IO_ADDR(DDRB), ECHO_BIT     ; Echo input
    cbi  _SFR_IO_ADDR(PORTB), TRIG_BIT    ; Trig low
    sbi  _SFR_IO_ADDR(DDRD), BUZ_BIT      ; Buzzer output
    cbi  _SFR_IO_ADDR(PORTD), BUZ_BIT     ; Buzzer off
    ldi  r24, 0
    sts  TCCR1A, r24                      ; normal mode
    ldi  r24, (1<<CS11)
    sts  TCCR1B, r24                      ; prescaler 8
    ret

; ---------------- delay_ms (r24 = ms, 1..255) ----------------
delay_ms:
1:  ldi  r30, lo8(4000)
    ldi  r31, hi8(4000)
2:  sbiw r30, 1                           ; 4 cycles per loop
    brne 2b                               ; 4000*4 = 16000 cycles = 1 ms
    dec  r24
    brne 1b
    ret

; ---------------- measure distance ----------------
; returns r25:r24 = cm, or 0xFFFF on timeout
.global bs_measure
bs_measure:
    ; ---- 10 us trigger pulse ----
    cbi  _SFR_IO_ADDR(PORTB), TRIG_BIT
    ldi  r18, 10
1:  dec  r18
    brne 1b                               ; ~2 us low
    sbi  _SFR_IO_ADDR(PORTB), TRIG_BIT
    ldi  r18, 53
2:  dec  r18
    brne 2b                               ; ~10 us high
    cbi  _SFR_IO_ADDR(PORTB), TRIG_BIT

    ; ---- wait for echo to go HIGH (timeout ~15 ms) ----
    lds  r18, TCNT1L
    lds  r19, TCNT1H                      ; t0
wait_high:
    sbic _SFR_IO_ADDR(PINB), ECHO_BIT     ; skip next if echo LOW
    rjmp got_high
    lds  r20, TCNT1L
    lds  r21, TCNT1H
    sub  r20, r18
    sbc  r21, r19                         ; elapsed
    cpi  r21, 0x75                        ; 0x7500 ticks ~ 15 ms
    brlo wait_high
    rjmp timeout

got_high:
    lds  r18, TCNT1L
    lds  r19, TCNT1H                      ; start of echo
wait_low:
    sbis _SFR_IO_ADDR(PINB), ECHO_BIT     ; skip next if echo HIGH
    rjmp got_low
    lds  r20, TCNT1L
    lds  r21, TCNT1H
    sub  r20, r18
    sbc  r21, r19
    cpi  r21, 0xB0                        ; ~22 ms max echo
    brlo wait_low
    rjmp timeout

got_low:
    lds  r20, TCNT1L
    lds  r21, TCNT1H
    sub  r20, r18
    sbc  r21, r19                         ; r21:r20 = width in ticks

    ; ---- distance = ticks / 116 (repeated subtraction) ----
    clr  r24
    clr  r25
div_loop:
    subi r20, 116
    sbci r21, 0
    brcs div_done
    adiw r24, 1
    rjmp div_loop
div_done:
    ret

timeout:
    ldi  r24, 0xFF
    ldi  r25, 0xFF
    ret

; ---------------- one full cycle: measure + alert ----------------
; returns r25:r24 = distance in cm (0xFFFF = none)
.global bs_step
bs_step:
    rcall bs_measure
    movw  r22, r24                        ; save distance

    mov   r18, r24
    and   r18, r25
    cpi   r18, 0xFF                       ; both bytes 0xFF -> timeout
    breq  buz_off

    cpi   r24, (THRESHOLD + 1)
    ldi   r18, 0
    cpc   r25, r18
    brsh  buz_off                         ; distance > 100 cm -> quiet

    cpi   r24, NEAR_LIMIT
    cpc   r25, r18
    brlo  buz_fast                        ; < 50 cm -> fast beeps

buz_slow:                                 ; 50..100 cm
    sbi   _SFR_IO_ADDR(PORTD), BUZ_BIT
    ldi   r24, 200
    rcall delay_ms
    cbi   _SFR_IO_ADDR(PORTD), BUZ_BIT
    ldi   r24, 200
    rcall delay_ms
    rjmp  step_done

buz_fast:                                 ; < 50 cm
    sbi   _SFR_IO_ADDR(PORTD), BUZ_BIT
    ldi   r24, 80
    rcall delay_ms
    cbi   _SFR_IO_ADDR(PORTD), BUZ_BIT
    ldi   r24, 80
    rcall delay_ms
    rjmp  step_done

buz_off:
    cbi   _SFR_IO_ADDR(PORTD), BUZ_BIT
    ldi   r24, 60
    rcall delay_ms

step_done:
    movw  r24, r22                        ; return distance
    ret
