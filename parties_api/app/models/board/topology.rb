# The shape of the board: which tiles, corners and edges touch each other.
#
# Everything has a number, in reading order (top to bottom, then left to right):
# tiles 0 to 18, corners 0 to 53, edges 0 to 71.
#
# The shape is the same in every game, so the lists below are worked out only
# once, when Rails loads this file.
module Board
  module Topology
    # Number of tiles in each row
    ROWS = [ 3, 4, 5, 4, 3 ].freeze

    # Steps [x, y] from the center of a tile to its six corners, clockwise from
    # the top. As on a screen, y grows downwards, so [0, -2] is straight up.
    # The proportions are not those of a real hexagon: this grid is only used to
    # spot corners that are in the same place, not to draw the board.
    CORNER_STEPS = [ [ 0, -2 ], [ 1, -1 ], [ 1, 1 ], [ 0, 2 ], [ -1, 1 ], [ -1, -1 ] ].freeze

    # 1. Place the center of each tile on a grid, as [x, y].
    #    Tiles are 2 apart in a row, and rows are 3 apart.
    #    Short rows start further right, so that they are centered.

    # The center of each tile (19).
    #   centers[0] => [2, 0]
    centers = ROWS.each_with_index.flat_map do |count, row|
      left_space = ROWS.max - count
      Array.new(count) { |column| [ left_space + 2 * column, 3 * row ] }
    end

    # 2. Find the six corners of each tile. Tiles that touch give the same
    #    position, and `uniq` keeps it once: that is how a corner gets one number.

    # For each tile, the positions of its six corners, in order around it (19).
    #   outlines[0] => [[2, -2], [3, -1], [3, 1], [2, 2], [1, 1], [1, -1]]
    outlines = centers.map { |x, y| CORNER_STEPS.map { |dx, dy| [ x + dx, y + dy ] } }

    # The position of every corner of the board, once each, in reading order (54).
    #   positions[4] => [3, -1]
    positions = outlines.flatten(1).uniq.sort_by { |x, y| [ y, x ] }

    # Gives the number of a corner from its position (54).
    #   corner_numbers[[3, -1]] => 4
    corner_numbers = positions.each_with_index.to_h

    # 3. An edge links two corners that follow each other around a tile.

    # The six sides of each tile, tile after tile, as two positions (114).
    # A side shared by two tiles is there twice.
    #   sides[0] => [[2, -2], [3, -1]]
    sides = outlines.flat_map { |outline| outline.zip(outline.rotate) }

    # The same sides, once each, in reading order (72).
    #   edges[0] => [[1, -1], [2, -2]]
    edges = sides.map(&:sort).uniq.sort_by { |(ax, ay), (bx, by)| [ ay + by, ax + bx ] }

    # 4. Build the lists used by the rest of the game. They only contain numbers,
    #    and below, `tile`, `corner`, `edge` and `other` are numbers too.

    # tile => its 6 corners (19)
    #   TILE_CORNERS[0] => [0, 3, 4, 7, 8, 12]
    TILE_CORNERS = outlines.map { |outline| outline.map { |position| corner_numbers[position] }.sort.freeze }.freeze

    # edge => the 2 corners it links (72)
    #   EDGE_CORNERS[0] => [0, 3]
    EDGE_CORNERS = edges.map { |ends| ends.map { |position| corner_numbers[position] }.sort.freeze }.freeze

    # tile => the tiles next to it: they share corners (19)
    #   TILE_NEIGHBORS[0] => [1, 3, 4]
    TILE_NEIGHBORS = TILE_CORNERS.each_with_index.map do |corners, tile|
      TILE_CORNERS.each_index.select { |other| other != tile && (TILE_CORNERS[other] & corners).any? }.freeze
    end.freeze

    # corner => the corners at the other end of its edges (54)
    #   CORNER_NEIGHBORS[4] => [0, 1, 8]
    CORNER_NEIGHBORS = positions.each_index.map do |corner|
      touching = EDGE_CORNERS.select { |ends| ends.include?(corner) }
      (touching.flatten - [ corner ]).sort.freeze
    end.freeze

    # edge => the edges that touch it: they share a corner (72)
    #   EDGE_NEIGHBORS[0] => [1, 6]
    EDGE_NEIGHBORS = EDGE_CORNERS.each_with_index.map do |ends, edge|
      EDGE_CORNERS.each_index.select { |other| other != edge && (EDGE_CORNERS[other] & ends).any? }.freeze
    end.freeze
  end
end
