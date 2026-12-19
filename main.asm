.include "src/header.inc"

.equ R_INIDISP   $2100
.equ R_OBJSEL    $2101
.equ R_BGMODE    $2105
.equ R_VMAINC    $2115
.equ R_VMADDL    $2116
.equ R_VMADDH    $2117
.equ R_VMDATAL   $2118
.equ R_CGADD     $2121
.equ R_CGDATA    $2122
.equ R_TM        $212C
.equ R_NMITIMEN  $4200
.equ R_HVBJOY    $4212
.equ R_RDNMI     $4210

.equ STATE_TITLE 0
.equ STATE_PLAY  1
.equ STATE_CLEAR 2
.equ STATE_FAULT 3

.RAMSECTION "GameVars" BANK 0 SLOT 1
  GameState     db
  SectorIdx     db
  CursorIdx     db
  SwitchMask    db
  TargetMask    db
  TickCount     dw
  TickLimit     dw
  TrainLane     db
  HazardLane    db
  JoyPrevH      db
  JoyEdgeH      db
  FrameCounter  db
.ENDS

.BANK 0 SLOT 0
.ORG $8000

.SECTION "ResetCode" FORCE
Start:
  sei
  clc
  xce
  rep #$30
  ldx #$1FFF
  txs

  sep #$20
  lda #$80
  sta R_INIDISP
  lda #$01
  sta R_BGMODE
  lda #$00
  sta R_OBJSEL
  lda #$17
  sta R_TM

  jsr LoadSanzoPalettes
  jsr LoadChrToVram
  jsr InitNewRun

  lda #$81
  sta R_NMITIMEN
  lda #$0F
  sta R_INIDISP

MainLoop:
  wai
  jmp MainLoop
.ENDS

.SECTION "Subroutines"
LoadSanzoPalettes:
  php
  sep #$20
  stz R_CGADD
  ldx #$0000
@Loop:
  lda PaletteData,x
  sta R_CGDATA
  inx
  cpx #(PaletteDataEnd - PaletteData)
  bne @Loop
  plp
  rts

LoadChrToVram:
  php
  sep #$20
  lda #$80
  sta R_VMAINC
  stz R_VMADDL
  stz R_VMADDH
  ldx #$0000
@Loop:
  lda ChrTilesStart,x
  sta R_VMDATAL
  inx
  cpx #(ChrTilesEnd - ChrTilesStart)
  bne @Loop
  plp
  rts

InitNewRun:
  php
  sep #$20
  stz SectorIdx
  stz CursorIdx
  lda #STATE_TITLE
  sta GameState
  jsr LoadSector
  plp
  rts

LoadSector:
  php
  sep #$20
  lda SectorIdx
  asl a
  asl a
  tax
  lda LevelTable,x
  sta TargetMask
  inx
  lda LevelTable,x
  sta TickLimit
  stz TickLimit+1
  inx
  lda LevelTable,x
  sta TrainLane
  inx
  lda LevelTable,x
  sta HazardLane
  stz SwitchMask
  stz TickCount
  stz TickCount+1
  plp
  rts

ReadJoypadEdge:
  php
  sep #$20
@WaitAuto:
  lda R_HVBJOY
  and #$01
  bne @WaitAuto

  lda $4219
  sta JoyEdgeH
  lda JoyPrevH
  eor #$FF
  and JoyEdgeH
  sta JoyEdgeH
  lda $4219
  sta JoyPrevH
  plp
  rts

UpdateGameplay:
  php
  sep #$20
  lda GameState
  cmp #STATE_TITLE
  beq @TitleInput
  cmp #STATE_PLAY
  beq @PlayStep
  bra @RestartInput

@TitleInput:
  lda JoyEdgeH
  and #$10
  beq @Done
  lda #STATE_PLAY
  sta GameState
  lda #SFX_CLEAR_BELL
  jsr QueueSfx
  bra @Done

@PlayStep:
  ; Right ($01) / Left ($02) cursor move
  lda JoyEdgeH
  and #$01
  beq @CheckLeft
  inc CursorIdx
  lda CursorIdx
  and #$03
  sta CursorIdx
  lda #SFX_RELAY_CLICK
  jsr QueueSfx

@CheckLeft:
  lda JoyEdgeH
  and #$02
  beq @CheckToggle
  dec CursorIdx
  lda CursorIdx
  and #$03
  sta CursorIdx
  lda #SFX_RELAY_CLICK
  jsr QueueSfx

@CheckToggle:
  ; A ($80) toggles active cursor bit
  lda JoyEdgeH
  and #$80
  beq @CheckVent
  ldx CursorIdx
  lda BitMaskTable,x
  eor SwitchMask
  sta SwitchMask
  lda #SFX_RELAY_CLICK
  jsr QueueSfx

@CheckVent:
  ; B ($40 via low byte or $80 check) - here Start check kept separate
  rep #$20
  inc TickCount
  lda TickCount
  cmp TickLimit
  bcc @Done16
  sep #$20
  lda SwitchMask
  and TargetMask
  cmp TargetMask
  beq @SectorCleared
  lda #STATE_FAULT
  sta GameState
  lda #SFX_FAULT_CHIME
  jsr QueueSfx
  bra @Done

@SectorCleared:
  inc SectorIdx
  lda SectorIdx
  cmp #$03
  bcc @NextSector
  lda #STATE_CLEAR
  sta GameState
  lda #SFX_CLEAR_BELL
  jsr QueueSfx
  bra @Done

@NextSector:
  lda #SFX_CLEAR_BELL
  jsr QueueSfx
  jsr LoadSector
  bra @Done

@RestartInput:
  lda JoyEdgeH
  and #$10
  beq @Done
  jsr InitNewRun
  bra @Done

@Done16:
  sep #$20
@Done:
  plp
  rts
.ENDS

.SECTION "VBlankHandler"
VBlankNMI:
  php
  sep #$20
  lda R_RDNMI
  inc FrameCounter
  jsr ReadJoypadEdge
  jsr UpdateGameplay
  plp
  rti
.ENDS

BitMaskTable:
  .db $01, $02, $04, $08

.include "src/palette.inc"
.include "src/levels.inc"
.include "src/audio_bank.inc"
.include "src/apu_upload.inc"

.SNESNATIVEVECTOR
  COP EmptyHandler
  BRK EmptyHandler
  ABORT EmptyHandler
  NMI VBlankNMI
  IRQ EmptyHandler
.ENDNATIVEVECTOR

.SNESEMUVECTOR
  COP EmptyHandler
  ABORT EmptyHandler
  NMI EmptyHandler
  RESET Start
  IRQ EmptyHandler
.ENDEMUVECTOR

EmptyHandler:
  rti
