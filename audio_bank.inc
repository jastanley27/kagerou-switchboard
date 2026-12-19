.equ SFX_NONE         $00
.equ SFX_RELAY_CLICK  $01
.equ SFX_BOILER_VENT  $02
.equ SFX_FAULT_CHIME  $03
.equ SFX_CLEAR_BELL   $04

.equ SPC_DIR_PAGE     $10
.equ SPC_DRV_ADDR     $0200

BrrDirectory:
  .dw $1100, $1100
  .dw $1109, $1109
  .dw $111B, $1124

BrrSamplesStart:
  .incbin "assets/brr/relay_click.brr"
  .incbin "assets/brr/boiler_vent.brr"
  .incbin "assets/brr/fault_chime.brr"
BrrSamplesEnd:

ChrTilesStart:
  .incbin "assets/chr/kagerou_tiles.4bpp"
ChrTilesEnd:
