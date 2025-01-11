-- Index into sprite table
local pieces = {
    WP = 1,
    WN = 2,
    WB = 3,
    WR = 4,
    WQ = 5,
    WK = 6,
    BP = 7,
    BN = 8,
    BB = 9,
    BR = 10,
    BQ = 11,
    BK = 12
}

local piece_sprites = {
    "Sprites/white_pawn.png",
    "Sprites/white_knight.png",
    "Sprites/white_bishop.png",
    "Sprites/white_rook.png",
    "Sprites/white_queen.png",
    "Sprites/white_king.png",
    "Sprites/black_pawn.png",
    "Sprites/black_knight.png",
    "Sprites/black_bishop.png",
    "Sprites/black_rook.png",
    "Sprites/black_queen.png",
    "Sprites/black_king.png"
}

local board_state = {
    {pieces.BR, pieces.BN, pieces.BB, pieces.BQ, pieces.BK, pieces.BB, pieces.BN, pieces.BR},
    {pieces.BP, pieces.BP, pieces.BP, pieces.BP, pieces.BP, pieces.BP, pieces.BP, pieces.BP},
    {0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0},
    {pieces.WP, pieces.WP, pieces.WP, pieces.WP, pieces.WP, pieces.WP, pieces.WP, pieces.WP},
    {pieces.WR, pieces.WN, pieces.WB, pieces.WQ, pieces.WK, pieces.WB, pieces.WN, pieces.WR}
}

local specifications = {
    x = 0,
    y = 0,
    length = 512,
    sprite = "Sprites/chess_board.png"
}

local offset = specifications.length / 64 / 3 + 4
local piece_specs = {
    x = specifications.x + offset,
    y = specifications.y + offset,
    offset = offset,
}

-- Returns x and y values of nearest piece to mouse click
local function find_nearest_piece(piece_positions, mouse_x, mouse_y)
    -- Find closest x first
    local closest_x = nil
    for x_val, _ in pairs(piece_positions) do
        if not closest_x then
            closest_x = x_val
        end
        if math.abs(x_val - mouse_x) < math.abs(closest_x - mouse_x) then
            closest_x = x_val
        end 
    end

    -- Find closest y
    local closest_y = nil
    for y_val, _ in pairs(piece_positions[closest_x]) do
        if not closest_y then
            closest_y = y_val
        end
        if math.abs(y_val - mouse_y) < math.abs(closest_y - mouse_y) then
            closest_y = y_val
        end
    end

    return closest_x, closest_y
end

local function switch_turn(white_turn)
    if white_turn then
        -- Black turn
        return false
    else
        -- White turn
        return true
    end
end

local function piece_is_white(piece)
    if piece >= pieces.WP and piece <= pieces.WK then
        return true
    end
    return false
end

local function piece_is_black(piece)
    if piece >= pieces.BP and piece <= pieces.BK then
        return true
    end
    return false
end

local function piece_can_be_selected(board_state, white_turn, piece)
    if white_turn then
        -- No piece or black piece
        if piece == 0 or piece_is_black(piece) then
            return false
        end
        return true
    end

    if not white_turn then
        -- No piece or white piece
        if piece == 0 or piece_is_white(piece) then
            return false
        end
        return true
    end
end

local function pieces_are_same_color(piece1, piece2)
    if piece_is_white(piece1) and piece_is_white(piece2) then
        return true
    end

    if piece_is_black(piece1) and piece_is_black(piece2) then
        return true
    end

    return false
end

local function inbounds(row, col)
    if row >= 1 and row <= 8 and col >=1 and col <= 8 then
        return true
    end
    return false
end

-- Returns table of {row, col} table moves
local function white_pawn_moves(board_state, selected_piece)
    local row = selected_piece.row
    local col = selected_piece.col

    local result = {}
    -- Capture up-left piece
    if inbounds(row - 1, col - 1) and piece_is_black(board_state[row - 1][col - 1]) then
        table.insert(result, {row - 1, col - 1})
    end

    -- Capture up-right piece
    if inbounds(row - 1, col + 1) and piece_is_black(board_state[row - 1][col + 1]) then
        table.insert(result, {row - 1, col + 1})
    end
    
    if not inbounds(row - 1, col) or board_state[row - 1][col] ~= 0 then
        return result
    end
    -- Jump one
    table.insert(result, {row - 1, col})

    if row ~= 7 or not inbounds(row - 2, col) or board_state[row - 2][col] ~= 0 then
        return result
    end
    -- Jump two
    table.insert(result, {row - 2, col})

    return result
end

local function black_pawn_moves(board_state, selected_piece)
    local row = selected_piece.row
    local col = selected_piece.col

    local result = {}
    -- Capture down-left piece
    if inbounds(row + 1, col - 1) and piece_is_white(board_state[row + 1][col - 1]) then
        table.insert(result, {row + 1, col - 1})
    end

    -- Capture down-right piece
    if inbounds(row + 1, col + 1) and piece_is_white(board_state[row + 1][col + 1]) then
        table.insert(result, {row + 1, col + 1})
    end
    
    if not inbounds(row + 1, col) or board_state[row + 1][col] ~= 0 then
        return result
    end
    -- Jump one
    table.insert(result, {row + 1, col})

    if row ~= 2 or not inbounds(row + 2, col) or board_state[row + 2][col] ~= 0 then
        return result
    end
    -- Jump two
    table.insert(result, {row + 2, col})

    return result
end

local function knight_moves(board_state, selected_piece)
    local row = selected_piece.row
    local col = selected_piece.col
    -- 1 row 2 columns, 2 rows 1 column, etc.
    local rules = {{1, 2}, {2, 1}, {-1, -2}, {-2, -1}, {1, -2}, {-2, 1}, {-1, 2}, {2, -1}}
    local result = {}

    for i = 1, #rules do
        local jump_row = row + rules[i][1]
        local jump_col = col + rules[i][2]
        if inbounds(jump_row, jump_col) then
            table.insert(result, {jump_row, jump_col})
        end
    end

    return result
end

local function bishop_moves(board_state, selected_piece)
    -- Directions
    local rules = {{1, 1}, {-1, 1}, {1, -1}, {-1, -1}}
    local result = {}
    local row = selected_piece.row
    local col = selected_piece.col

    for rule = 1, #rules do
        for i = 1, 7 do
            local jump_row = row + rules[rule][1] * i
            local jump_col = col + rules[rule][2] * i
            if not inbounds(jump_row, jump_col) then
                break
            end
            table.insert(result, {jump_row, jump_col})
            if board_state[jump_row][jump_col] ~= 0 then
                break
            end
        end
    end

    return result
end

local function rook_moves(board_state, selected_piece)
    -- Directions
    local rules = {{1, 0}, {-1, 0}, {0, -1}, {0, 1}}
    local result = {}
    local row = selected_piece.row
    local col = selected_piece.col

    for rule = 1, #rules do
        for i = 1, 7 do
            local jump_row = row + rules[rule][1] * i
            local jump_col = col + rules[rule][2] * i
            if not inbounds(jump_row, jump_col) then
                break
            end
            table.insert(result, {jump_row, jump_col})
            if board_state[jump_row][jump_col] ~= 0 then
                break
            end
        end
    end

    return result
end

local function queen_moves(board_state, selected_piece)
    local diagonals = bishop_moves(board_state, selected_piece)
    local files = rook_moves(board_state, selected_piece)

    local result = {}
    for i = 1, #diagonals do
        table.insert(result, diagonals[i])
    end
    for i = 1, #files do
        table.insert(result, files[i])
    end

    return result
end

local function king_moves(board_state, selected_piece)
    local row = selected_piece.row
    local col = selected_piece.col
    local rules = {{1, 1}, {-1, -1}, {-1, 1}, {1, -1}, {0, 1}, {1, 0}, {-1, 0}, {0, -1}}
    
    local result = {}
    for i = 1, #rules do
        local jump_row = row + rules[i][1]
        local jump_col = col + rules[i][2]
        if inbounds(jump_row, jump_col) then
            table.insert(result, {jump_row, jump_col})
        end
    end

    return result
end

-- Pieces index into this table
local move_functions = {
    white_pawn_moves,
    knight_moves,
    bishop_moves,
    rook_moves,
    queen_moves,
    king_moves,
    black_pawn_moves,
    knight_moves,
    bishop_moves,
    rook_moves,
    queen_moves,
    king_moves
}

-- Returns table of {row, col} table moves
local function possible_moves(board_state, selected_piece)
    local moving_piece = board_state[selected_piece.row][selected_piece.col]
    return move_functions[moving_piece](board_state, selected_piece)
end

-- Returns whether or not the move is illegal
local function illegal_move(board_state, selected_piece, target_piece)
    local first_piece = board_state[selected_piece.row][selected_piece.col]
    local second_piece = board_state[target_piece.row][target_piece.col]

    local legal_moves = possible_moves(board_state, selected_piece)
    for i = 1, #legal_moves do
        local legal_move = legal_moves[i]
        if legal_move[1] == target_piece.row and legal_move[2] == target_piece.col then
            return false
        end
    end
    return true
end

-- selected_piece = {row, col}
-- target_piece = {row, col}
local function move_is_possible(board_state, selected_piece, target_piece)
    local first_piece = board_state[selected_piece.row][selected_piece.col]
    local second_piece = board_state[target_piece.row][target_piece.col]

    if pieces_are_same_color(first_piece, second_piece) then
        return false
    end
    if illegal_move(board_state, selected_piece, target_piece) then
        return false
    end

    return true
end

return {
    pieces = pieces,
    piece_sprites = piece_sprites,
    bitboards = bitboards,
    specifications = specifications,
    piece_specs = piece_specs,
    board_state = board_state,

    find_nearest_piece = find_nearest_piece,
    piece_can_be_selected = piece_can_be_selected,
    switch_turn = switch_turn,
    move_is_possible = move_is_possible
}