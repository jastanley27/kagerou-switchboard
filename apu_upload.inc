.equ R_APU0 $2140
.equ R_APU1 $2141
.equ R_APU2 $2142
.equ R_APU3 $2143

.RAMSECTION "AudioVars" BANK 0 SLOT 1
  SfxSeqId   db
  SfxPending db
.ENDS

QueueSfx:
  php
  sep #$20
  sta SfxPending
  inc SfxSeqId
  lda SfxSeqId
  sta R_APU0
  plp
  rts
