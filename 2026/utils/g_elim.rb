module Utils
    # TODO: maybe we do LU factorization lowkey
    class GaussianElim
        # Given as an array of variables
        def initialize(variables)
            @vars = variables.sort
            @system = []
            @system_as_map = []
            @L = [] # lower triangular matrix, to be filled in later
            @U = [] # upper triangular matrix, to be filled in later
            @needs_factoring = true
        end

        # TODO: take in an array or a hashmap for coeffs?
        # NOTE: to give this coeffs map with a default of 0
        def register_line(coeffs)
            @needs_factoring = true
            @system_as_map << coeffs
            @system << @vars.map do |var|
                coeffs[var]
            end
        end

        # Main entry point into the gaussian solver
        def solve(solution)
            # Essentially, if we havent factorized, we should first call factorize
            if @needs_factoring
                factorize()
            end

            # TODO: use LU factorization to solve for solution
            lu_solve(solution)
        end

        private

        # Internal helper to factorize into LU components
        # NOTE: we will not do row pivoting
        def factorize()
            systemEq = @system.dup
            # we will store a 2D array consisting of the column factors for each LU factorization iteration
            lfactors = []

            length = systemEq.length

            for i in 0..length-1
                lfactor = Array.new(length - 1 - i - 1) { 0 }

                # TODO: fk i think you need to do row pivoting
                if systemEq[i][i] == 0
                end




            end
            # Mark factoring of current version of @system as complete
            @needs_factoring = false
        end

        # Internal solve function for using the LU factors to solve for a solution of the system
        def lu_solve(solution)
        end
    end
end
