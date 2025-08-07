
function [tx_symbols, rx_bits, success, FAR, FRR] = simulate_puf_cdma_with_farfrr(C, bitstream, SNR_dB, threshold)
    if nargin < 4
        threshold = 0.8;
    end

    if ischar(C) || isstring(C)
        C = double(char(C)) - '0';
    end
    C = reshape(C, 1, []);

    spreading_sequence = generate_cdma_sequence_from_puf(C);
    chips_per_bit = length(spreading_sequence);

    tx_symbols = [];
    for bit = bitstream
        chip = spreading_sequence * (2 * bit - 1); % BPSK modulated chip
        tx_symbols = [tx_symbols chip];
    end

    % Add AWGN
    tx_power = mean(abs(tx_symbols).^2);
    noise_power = tx_power / (10^(SNR_dB/10));
    noise = sqrt(noise_power / 2) * randn(size(tx_symbols));
    rx_signal = tx_symbols + noise;

    rx_bits = zeros(1, length(bitstream));
    for i = 1:length(bitstream)
        idx = (i-1)*chips_per_bit + 1 : i*chips_per_bit;
        segment = rx_signal(idx);
        corr = sum(segment .* spreading_sequence);
        rx_bits(i) = corr > 0;
    end

    % Confidence check
    confidence_scores = zeros(1, length(bitstream));
    for i = 1:length(bitstream)
        idx = (i-1)*chips_per_bit + 1 : i*chips_per_bit;
        segment = rx_signal(idx);
        norm_corr = sum(segment .* spreading_sequence) / norm(spreading_sequence);
        confidence_scores(i) = abs(norm_corr);
    end

    correct = (rx_bits == bitstream);
    success = all(correct);

    % FAR and FRR
    FAR = sum(confidence_scores > threshold & ~correct) / length(bitstream);  % False accept
    FRR = sum(confidence_scores < threshold & correct) / length(bitstream);   % False reject
end

function seq = generate_cdma_sequence_from_puf(C)
    if ischar(C) || isstring(C)
        C = double(char(C)) - '0';
    end
    C = reshape(C, 1, []);
    rng(sum(C .* (1:length(C)))); % Seed from challenge
    seq = randi([0 1], 1, 64);
    seq = 2*seq - 1; % BPSK-style chip
end
