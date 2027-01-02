require "test_helper"

module Board
  class TopologyTest < ActiveSupport::TestCase
    test "the board has 19 tiles, 54 corners and 72 edges" do
      assert_equal 19, Topology::TILE_CORNERS.size
      assert_equal 54, Topology::CORNER_NEIGHBORS.size
      assert_equal 72, Topology::EDGE_CORNERS.size
    end

    test "every tile has 6 corners, and together they use all the corners" do
      assert(Topology::TILE_CORNERS.all? { |corners| corners.uniq.size == 6 })
      assert_equal (0..53).to_a, Topology::TILE_CORNERS.flatten.uniq.sort
    end

    test "a corner belongs to several tiles but has one number" do
      tiles = Topology::TILE_CORNERS.each_index.select { |tile| Topology::TILE_CORNERS[tile].include?(22) }

      assert_equal [ 3, 7, 8 ], tiles
    end

    test "finds what is next to a place in the middle of the board" do
      assert_equal [ 17, 22, 23, 28, 29, 34 ], Topology::TILE_CORNERS[8]
      assert_equal [ 4, 5, 8, 10, 13, 14 ], Topology::TILE_NEIGHBORS[9]
      assert_equal [ 16, 17, 28 ], Topology::CORNER_NEIGHBORS[22]
      assert_equal [ 19, 25 ], Topology::EDGE_CORNERS[30]
      assert_equal [ 21, 29, 31, 37 ], Topology::EDGE_NEIGHBORS[30]
    end

    test "places on the coast have fewer neighbors" do
      assert_equal [ 1, 3, 4 ], Topology::TILE_NEIGHBORS[0]
      assert_equal({ 3 => 6, 4 => 6, 6 => 7 }, Topology::TILE_NEIGHBORS.map(&:size).tally)
      assert_equal({ 2 => 18, 3 => 36 }, Topology::CORNER_NEIGHBORS.map(&:size).tally)
    end

    test "if A is next to B, then B is next to A" do
      [ Topology::TILE_NEIGHBORS, Topology::CORNER_NEIGHBORS, Topology::EDGE_NEIGHBORS ].each do |list|
        list.each_with_index do |neighbors, place|
          assert(neighbors.all? { |neighbor| list[neighbor].include?(place) })
          assert_not_includes neighbors, place
        end
      end
    end
  end
end
