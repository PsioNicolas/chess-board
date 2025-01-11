-- offset - offset of sprite in square
-- length - length of board
local function draw_state(board_state, x, y, offset, length, piece_sprites, piece_positions)
    x = x + offset
    y = y + offset
    local spacing = length / 8
    local square_offset = 24

    for row = 1, 8 do
        for col = 1, 8 do
            piece = board_state[row][col]
            -- Check if there's a piece on the square
            if piece ~= 0 then
                love.graphics.draw(piece_sprites[piece], x, y, 0, 2, 2)
            end
            local square_x, square_y = math.floor(x) + square_offset, math.floor(y) + square_offset
            if not piece_positions[square_x] then
                piece_positions[square_x] = {}
            end
            piece_positions[square_x][square_y] = {row = row, col = col}
            x = (x + spacing) % length
        end
        y = y + spacing
    end
end

local function select_box_pos(selected_piece, length)
    local spacing = length / 8
    local box_x, box_y = 0, 0
    local row = selected_piece.row
    local col = selected_piece.col
    box_x = box_x + ((col-1) * spacing)
    box_y = box_y + ((row-1) * spacing)
    return box_x, box_y
end

return {
    draw_board = function (board_img, x, y)
        love.graphics.draw(board_img, x, y, 0, 2, 2)
    end,

    draw_state = draw_state,
    select_box_pos = select_box_pos
}