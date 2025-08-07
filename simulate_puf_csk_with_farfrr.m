
function [tx_symbols, rx_bits, success, FAR, FRR] = simulate_puf_csk_with_farfrr(C, bitstream, M, SNR_dB, threshold)
    if nargin < 5
        threshold = 0.75;
    end

    if ischar(C) || isstring(C)
        C = double(char(C)) - '0';
    end
    C = reshape(C, 1, []);

    N_bits = log2(M);
    codebook = hadamard(M);
    codebook = codebook ./ sqrt(M);
    bitstream = reshape(bitstream, N_bits, [])';
    symbol_indices = bi2de(bitstream, 'left-msb') + 1;

    R = arbiter_puf_sim(C, M);
    [~, perm_indices] = sort(R);
    perm_indices = mod(perm_indices - 1, M) + 1;
    permuted_codebook = codebook(perm_indices, :);

    tx_symbols = permuted_codebook(symbol_indices, :);
    tx_signal = reshape(tx_symbols.', 1, []);

    tx_power = mean(abs(tx_signal).^2);
    noise_power = tx_power / (10^(SNR_dB/10));
    noise = sqrt(noise_power/2) * randn(size(tx_signal));
    rx_signal = tx_signal + noise;

    rx_symbols = reshape(rx_signal, size(permuted_codebook, 2), []).';
    rx_bits = zeros(1, N_bits * size(rx_symbols,1));
    FAR_count = 0;
    FRR_count = 0;

    for i = 1:size(rx_symbols,1)
        corrs = sum(rx_symbols(i,:) .* permuted_codebook, 2);
        [max_corr, idx] = max(corrs);
        correct_idx = symbol_indices(i);
        corr_correct = corrs(correct_idx);

        if corr_correct < threshold * max(corrs)
            FRR_count = FRR_count + 1;
        end
        if (idx ~= correct_idx) && (corrs(idx) >= threshold * max(corrs))
            FAR_count = FAR_count + 1;
        end

        bits = de2bi(idx-1, N_bits, 'left-msb');
        rx_bits(1,(i-1)*N_bits+1:i*N_bits) = bits;
    end

    bitstream_flat = reshape(bitstream', 1, []);
    success = all(rx_bits == bitstream_flat);
    FAR = FAR_count / size(rx_symbols,1);
    FRR = FRR_count / size(rx_symbols,1);
end
