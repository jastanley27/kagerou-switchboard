.equ APU_PORT0     $F4
.equ APU_REGADDR   $F2
.equ APU_REGDATA   $F3

.equ DSP_MVOLL     $0C
.equ DSP_MVOLR     $1C
.equ DSP_EVOLL     $2C
.equ DSP_EVOLR     $3C
.equ DSP_KON       $4C
.equ DSP_KOF       $5C
.equ DSP_FLG       $6C
.equ DSP_ESA       $6D
.equ DSP_EDL       $7D
.equ DSP_EON       $4D
.equ DSP_EFB       $0D
.equ DSP_NON       $3D
.equ DSP_DIR       $5D
.equ DSP_FIR0      $0F

.equ ECHO_ESA      $60
.equ ECHO_EDL      $02
.equ RAM_LAST_ID   $00F0
.equ RAM_VENT_TMR  $00F1

.org $0200
SpcDriverStart:
  mov A, #$60
  mov X, #DSP_FLG
  call WriteDsp

  mov A, #ECHO_ESA
  mov X, #DSP_ESA
  call WriteDsp

  mov A, #ECHO_EDL
  mov X, #DSP_EDL
  call WriteDsp

  mov A, #$10
  mov X, #DSP_DIR
  call WriteDsp

  mov A, #$68
  mov X, #DSP_MVOLL
  call WriteDsp
  mov A, #$68
  mov X, #DSP_MVOLR
  call WriteDsp

  mov A, #$28
  mov X, #DSP_EFB
  call WriteDsp
  mov A, #$24
  mov X, #DSP_EVOLL
  call WriteDsp
  mov A, #$24
  mov X, #DSP_EVOLR
  call WriteDsp

  mov A, #$7F
  mov X, #DSP_FIR0
  call WriteDsp

  mov A, #$84
  mov X, #DSP_NON
  call WriteDsp
  mov A, #$88
  mov X, #DSP_EON
  call WriteDsp

  mov A, #$0B
  mov X, #DSP_FLG
  call WriteDsp

  mov RAM_LAST_ID, #$00
  mov APU_PORT0, #$00

PollLoop:
  mov A, APU_PORT0
  cmp A, RAM_LAST_ID
  beq TickTimers
  mov RAM_LAST_ID, A
  cmp A, #$01
  beq PlayRelay
  cmp A, #$02
  beq PlayVent
  cmp A, #$03
  beq PlayFault
  cmp A, #$04
  beq PlayClear
  bra TickTimers

PlayRelay:
  mov Y, #$10
  mov A, #$00
  mov X, #$18
  call SetupVoice
  mov A, #$02
  mov X, #DSP_KON
  call WriteDsp
  bra TickTimers

PlayVent:
  mov Y, #$20
  mov A, #$01
  mov X, #$07
  call SetupVoice
  mov RAM_VENT_TMR, #$1C
  mov A, #$04
  mov X, #DSP_KON
  call WriteDsp
  bra TickTimers

PlayFault:
  mov Y, #$30
  mov A, #$02
  mov X, #$06
  call SetupVoice
  mov A, #$08
  mov X, #DSP_KON
  call WriteDsp
  bra TickTimers

PlayClear:
  mov Y, #$30
  mov A, #$02
  mov X, #$0C
  call SetupVoice
  mov A, #$08
  mov X, #DSP_KON
  call WriteDsp

TickTimers:
  mov A, RAM_VENT_TMR
  beq PollLoop
  dec RAM_VENT_TMR
  bne PollLoop
  mov A, #$04
  mov X, #DSP_KOF
  call WriteDsp
  bra PollLoop

SetupVoice:
  push X
  mov X, Y
  inc X
  inc X
  inc X
  inc X
  call WriteDsp
  mov A, #$60
  mov X, Y
  call WriteDsp
  inc X
  call WriteDsp
  pop A
  mov X, Y
  inc X
  inc X
  inc X
  call WriteDsp
  mov A, #$00
  dec X
  call WriteDsp
  mov A, #$FA
  mov X, Y
  inc X
  inc X
  inc X
  inc X
  inc X
  call WriteDsp
  mov A, #$A8
  inc X
  call WriteDsp
  ret

WriteDsp:
  mov APU_REGADDR, X
  mov APU_REGDATA, A
  ret
SpcDriverEnd:
