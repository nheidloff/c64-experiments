; ---------------------------------------------------------------------------
; Build-time invariants
; ---------------------------------------------------------------------------

    .assert (hero_sprite & $3f) = 0, error, "hero sprite is not 64-byte aligned"
    .assert (monster_a_sprite & $3f) = 0, error, "monster A sprite is not 64-byte aligned"
    .assert (monster_b_sprite & $3f) = 0, error, "monster B sprite is not 64-byte aligned"
    .assert (bullet_sprite & $3f) = 0, error, "bullet sprite is not 64-byte aligned"
    .assert (gold_sprite & $3f) = 0, error, "gold sprite is not 64-byte aligned"
    .assert (gold_highlight_sprite & $3f) = 0, error, "gold highlight sprite is not 64-byte aligned"
    ; To the VIC-II, $1000-$1fff mirrors the character ROM, so sprite data
    ; placed there would be drawn as glyphs. Keep the whole block below it.
    .assert gold_highlight_sprite + 64 <= $1000, error, "sprite data must stay below the VIC-II character ROM image"

    .assert (CELL_PIXELS .mod SPEED_HERO) = 0, error, "hero speed must divide a cell"
    .assert (CELL_PIXELS .mod SPEED_MONSTER) = 0, error, "monster speed must divide a cell"
    .assert (CELL_PIXELS .mod SPEED_BULLET) = 0, error, "bullet speed must divide a cell"

    .assert MAZE_TOP + MAZE_HEIGHT <= MESSAGE_ROW, error, "the maze overruns the message row"
    .assert MAZE_WIDTH <= 40, error, "the maze is wider than the screen"
    .assert VIC_SCREEN_X + (GRID_WIDTH - 1) * CELL_PIXELS + CELL_PIXELS <= 344, error, "the maze overruns the visible screen"

    .assert entry = $080d, error, "BASIC SYS address no longer matches entry point"
