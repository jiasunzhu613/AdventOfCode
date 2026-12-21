module Utils
    class Heap
        attr_reader :data
        # Let's do lazy way of instantiating heap for now! which is nlogn complexity by calling insert and iterating over each value
        # Allow key to define a custom user inputted function for determine which element determines the order of the value, e.g. user can give lambda with array accessor

        # Note on function syntax
        # argument: -> defines an optional keyword
        # argument= -> define an optional positional
        def initialize(arr, key: ->(a) { a }, type: Heap.min)
            raise ArgumentError, "Type should be one of Heap.min or Heap.max" if not [Heap.min, Heap.max].include?(type)

            @comparator = type # this should be one of min or max
            @key = key_wrapper(key) # get key for comparator to use

            @data = []
            arr.each do |val|
                @data << val
                bubble_up()
            end
        end

        def empty?()
            @data.empty?
        end

        # Returns top value
        def top()
            @data[0]
        end

        # Pop out top value
        def pop()
            return nil if @data.empty?

            return @data.pop if @data.length == 1

            length = @data.length

            # swap 0 index with last element
            @data[0], @data[length - 1] = @data[length - 1], @data[0]
            top = @data.pop

            bubble_down()

            top
        end

        def push(element)
            @data << element
            bubble_up()
        end

        # Note: min and max, defined as static class functions
        def self.min()
            :<.to_proc # convert the < operator to a procedure so that it can be called with the .call syntax
        end

        def self.max()
            :>.to_proc # convert the < operator to a procedure so that it can be called with the .call syntax
        end

        # Below are all heap internal helpers
        private

        # NOTE: this is used after popping out top element
        # Called after we moved last val to top, so we need to bubble it down to right position
        # We always swap with the more extreme of the two children based on comparator
        def bubble_down()
            length = @data.length

            curr_ind = 0
            curr_comp_val = @key.call(@data[curr_ind])

            left_ind = child(curr_ind)
            left_comp_val = @key.call(@data[left_ind])

            right_ind = left_ind + 1
            right_comp_val = @key.call(@data[right_ind])

            # we only need to swap if there is an element that returns true on (curr compared to new)
            while curr_ind < length
                curr_left_comp = left_comp_val != nil ? @comparator.call(curr_comp_val, left_comp_val) : nil
                curr_right_comp = right_comp_val != nil ? @comparator.call(curr_comp_val, right_comp_val) : nil

                break if curr_left_comp == nil and curr_right_comp == nil

                if curr_left_comp == nil and not curr_left_comp
                    @data[curr_ind], @data[right_ind] = @data[right_ind], @data[curr_ind]
                    break
                end

                if curr_right_comp == nil and not curr_right_comp
                    @data[curr_ind], @data[left_ind] = @data[left_ind], @data[curr_ind]
                    break
                end

                # current value is in the right place if it is relatively larger/smaller than both children
                # this is heap property of relative order
                break if curr_left_comp and curr_right_comp

                # remaining possibilities
                # lets just consider min heap
                # 1) curr < left but curr > right => then right should be swapped up
                # 2) curr < right but curr > left => then left should be swapped up
                # 3) curr > left and curr > right => then need to check left < right, if true then swap left up
                #                                                                     if false then swap right up

                if curr_left_comp and not curr_right_comp
                    @data[curr_ind], @data[right_ind] = @data[right_ind], @data[curr_ind]
                    curr_ind = right_ind
                elsif not curr_left_comp and curr_right_comp
                    @data[curr_ind], @data[left_ind] = @data[left_ind], @data[curr_ind]
                    curr_ind = left_ind
                else
                    left_right_comp = @comparator.call(left_comp_val, right_comp_val)

                    if left_right_comp
                        @data[curr_ind], @data[left_ind] = @data[left_ind], @data[curr_ind]
                        curr_ind = left_ind
                    else
                        @data[curr_ind], @data[right_ind] = @data[right_ind], @data[curr_ind]
                        curr_ind = right_ind
                    end
                end

                left_ind = child(curr_ind)
                left_comp_val = @key.call(@data[left_ind])

                right_ind = left_ind + 1
                right_comp_val = @key.call(@data[right_ind])
            end
        end

        # NOTE: this is used for adding new elements to the heap
        # Bubble up last index to its appropriate position
        def bubble_up()
            curr_ind = @data.length - 1
            curr_comp_val = @key.call(@data[curr_ind])

            parent_ind = parent(curr_ind)
            parent_comp_val = @key.call(@data[parent_ind])

            while curr_ind > 0 and @comparator.call(curr_comp_val, parent_comp_val)
                # comparator only returns true when we need to swap curr and parent values, so we swap
                @data[curr_ind], @data[parent_ind] = @data[parent_ind], @data[curr_ind]

                curr_ind = parent_ind

                parent_ind = parent(curr_ind)
                parent_comp_val = @key.call(@data[parent_ind])
            end
        end

        def parent(ind)
            (ind - 1).div(2)
        end

        def child(ind)
            ind * 2 + 1
        end

        def key_wrapper(key_func)
            -> (val) {
                val != nil ? key_func.call(val) : nil
            }
        end
    end
end

if __FILE__ == $0
    require "minitest/autorun"

    class HeapTest < Minitest::Test
        def test_type_argument_error
            assert_raises(ArgumentError) do
                _ = Utils::Heap.new([], type: "hi")
            end

            random_comparator = ->() { :* }
            assert_raises(ArgumentError) do
                _ = Utils::Heap.new([], type: random_comparator)
            end
        end

        def test_init
            values = [3, 4, 5, 2, 1, 7, 6, 9, 8]

            min_heap = Utils::Heap.new(values, type: Utils::Heap.min)
            max_heap = Utils::Heap.new(values, type: Utils::Heap.max)

            expected_min = [1, 2, 5, 4, 3, 7, 6, 9, 8]
            assert_equal(expected_min, min_heap.data)

            expected_max = [9, 8, 6, 7, 1, 4, 5, 2, 3]
            assert_equal(expected_max, max_heap.data)
        end

        def test_min_top
            values = [3, 4, 5, 2, 1, 7, 6, 9, 8]

            min_heap = Utils::Heap.new(values, type: Utils::Heap.min)
            assert_equal(1, min_heap.top)
        end

        def test_max_top
            values = [3, 4, 5, 2, 1, 7, 6, 9, 8]

            max_heap = Utils::Heap.new(values, type: Utils::Heap.max)
            assert_equal(9, max_heap.top)
        end

        def test_min_pop_then_top
            values = [3, 4, 5, 2, 1, 7, 6, 9, 8]

            min_heap = Utils::Heap.new(values, type: Utils::Heap.min)

            first = min_heap.pop
            assert_equal(first, 1)

            assert_equal(2, min_heap.top)
        end

        def test_max_pop_then_top
            values = [3, 4, 5, 2, 1, 7, 6, 9, 8]

            max_heap = Utils::Heap.new(values, type: Utils::Heap.max)

            first = max_heap.pop
            assert_equal(first, 9)

            assert_equal(8, max_heap.top)
        end

        def test_min_pop_all
            values = [3, 4, 5, 2, 1, 7, 6, 9, 8]

            min_heap = Utils::Heap.new(values, type: Utils::Heap.min)

            while not min_heap.empty?
                min_heap.pop
            end

            assert(min_heap.empty?)
        end

        def test_max_pop_all
            values = [3, 4, 5, 2, 1, 7, 6, 9, 8]

            max_heap = Utils::Heap.new(values, type: Utils::Heap.max)

            while not max_heap.empty?
                max_heap.pop
            end

            assert(max_heap.empty?)
        end

        def test_custom_key
            custom_key = ->(a) { a[0] }
            keys = [3, 4, 5, 2, 1, 7, 6, 9, 8]
            values = Array.new(9) { "aoc26" }

            arr = keys.each_with_index.map do |k, ind|
                [k, values[ind]]
            end


            max_heap = Utils::Heap.new(arr, key: custom_key, type: Utils::Heap.max)

            first = max_heap.pop
            assert_equal([9, "aoc26"], first)

            assert_equal([8, "aoc26"], max_heap.top)
        end
    end
end
