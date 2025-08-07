
function [tx_symbols, rx_bits, success] = simulate_puf_csk(C, bitstream, M, L, SNR_dB)
    % simulate_puf_csk - Simulates a PUF-assisted CSK communication using customizable Hadamard codebook
    % Inputs:
    %   C         - Challenge (string or binary vector)
    %   bitstream - Data bits to transmit
    %   M         - Number of CSK symbols (must be <= L)
    %   L         - Length of each spreading code (must be power of 2)
    %   SNR_dB    - Signal-to-noise ratio in dB
    % Outputs:
    %   tx_symbols - Transmitted chip sequences
    %   rx_bits    - Recovered data bits
    %   success    - True if bitstream recovered correctly

    if nargin < 4
        error('Usage: simulate_puf_csk(C, bitstream, M, L, SNR_dB)');
    end
    if nargin < 5
        SNR_dB = 20;
    end
    if ischar(C) || isstring(C)
        C = double(char(C)) - '0';
    end
    C = reshape(C, 1, []);

    % === Setup ===
    if mod(log2(M),1) ~= 0
        error('M must be a power of 2 for symbol encoding.');
    end
    if mod(log2(L),1) ~= 0
        error('L must be a power of 2 for Hadamard codebook.');
    end
    if M > L
        error('M must be less than or equal to L');
    end

    N_bits = log2(M);                    % Bits per CSK symbol
    num_symbols = length(bitstream) / N_bits;
    bitstream = reshape(bitstream, N_bits, [])';

    % === Generate Orthogonal Codebook ===
    codebook = generate_extended_codebook(M, L);  % Use external file

    % === PUF-derived permutation ===
    R = arbiter_puf_sim(C, M);
    [~, perm_indices] = sort(R);
    perm_indices = mod(perm_indices - 1, M) + 1;
    permuted_codebook = codebook(perm_indices, :);

    % === Symbol mapping ===
    symbol_indices = bi2de(bitstream, 'left-msb') + 1;
    tx_symbols = permuted_codebook(symbol_indices, :);
    tx_signal = reshape(tx_symbols.', 1, []);

    % Add AWGN
    tx_power = mean(abs(tx_signal).^2);
    noise_power = tx_power / (10^(SNR_dB/10));
    noise = sqrt(noise_power/2) * randn(size(tx_signal));
    rx_signal = tx_signal + noise;

    % === Demodulation ===
    rx_symbols = reshape(rx_signal, L, []).';
    rx_bits = zeros(1, N_bits * size(rx_symbols,1));
    for i = 1:size(rx_symbols,1)
        corrs = sum(rx_symbols(i,:) .* permuted_codebook, 2);
        [~, idx] = max(corrs);
        bits = de2bi(idx-1, N_bits, 'left-msb');
        rx_bits((i-1)*N_bits+1:i*N_bits) = bits;
    end

    rx_bits = reshape(rx_bits, 1, []);
    original_bits = reshape(bitstream', 1, []);
    success = all(rx_bits == original_bits);
end
