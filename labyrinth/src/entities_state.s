; ---------------------------------------------------------------------------
; Entity state
; ---------------------------------------------------------------------------

.segment "BSS"
ent_cell_x:     .res ENT_COUNT
ent_cell_y:     .res ENT_COUNT
ent_off:        .res ENT_COUNT
ent_dir:        .res ENT_COUNT
ent_speed:      .res ENT_COUNT
ent_alive:      .res ENT_COUNT
ent_px_lo:      .res ENT_COUNT
ent_px_hi:      .res ENT_COUNT
ent_py:         .res ENT_COUNT
row_chars:      .res MAZE_WIDTH
