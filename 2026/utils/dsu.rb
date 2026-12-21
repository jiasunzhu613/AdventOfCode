module Utils
    class DisjointSet
        attr_reader :sets

        def initialize(values = [])
            @sets = values.length
            @data = {}
            @sizes = {} # size of sets for node n

            values.each do |val|
                @data[val] = val
                @sizes[val] = 1
            end
        end

        def unify(a, b)
            return if same_set?(a, b)

            a = find(a)
            b = find(b)

            if size(a) >= size(b)
                @data[b] = a
                @sizes[a] += @sizes[b]
                @sizes[b] = 0
            else
                @data[a] = b
                @sizes[b] += @sizes[a]
                @sizes[a] = 0
            end

            @sets -= 1
        end

        def find(a)
            root = a
            while @data[root] != root
                root = @data[root]
            end

            # path compression
            # follow each node on the path to the root and point it directly to the root
            while a != root
                next_node = @data[a]
                @data[a] = root # point node a to root directly
                a = next_node
            end

            root
        end

        def same_set?(a, b)
            find(a) == find(b)
        end

        def size(a)
            @sizes[find(a)]
        end

        def add(a)
            @sets += 1
            @data[a] = a
            @sizes[a] = 1
        end
    end
end

if __FILE__ == $0
    require "minitest/autorun"

    class DisjointSetTest < Minitest::Test
        def test_find
            dsu = Utils::DisjointSet.new([1, 2, 3, 4, 5])

            dsu.unify(1, 2)
            dsu.unify(4, 5)

            assert(dsu.same_set?(1, 2))
            assert(dsu.same_set?(4, 5))
            assert_equal(2, dsu.size(1))
            assert_equal(2, dsu.size(2))
            assert_equal(2, dsu.size(4))
            assert_equal(2, dsu.size(5))

            dsu.unify(2, 5)
            assert(dsu.same_set?(1, 5))
            assert_equal(4, dsu.size(1))
            assert_equal(4, dsu.size(2))
            assert_equal(4, dsu.size(4))
            assert_equal(4, dsu.size(5))
        end
    end
end
