
function codebook = generate_extended_codebook(M, L)
    % generate_extended_codebook - Generates M orthogonal spreading codes of length L using Hadamard matrix
    % Inputs:
    %   M - Number of CSK symbols (codewords)
    %   L - Desired code length (must be power of 2)
    % Output:
    %   codebook - M x L matrix where each row is an orthogonal spreading code

    if mod(log2(L),1) ~= 0
        error('L must be a power of 2');
    end

    if M > L
        error('M cannot exceed code length L');
    end

    H = hadamard(L);               % Generate full Hadamard matrix
    codebook = H(1:M, :) ./ sqrt(L);  % Normalize energy
end
