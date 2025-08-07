function codes = generate_orthogonal_codes(num_codes, code_length)
    % Generate a set of orthogonal spreading codes using Hadamard matrix
    H = hadamard(2^nextpow2(code_length));
    codes = H(1:num_codes, 1:code_length);
end