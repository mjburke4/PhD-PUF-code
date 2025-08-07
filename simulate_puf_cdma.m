
function [tx_signal, rx_bits, success] = simulate_puf_cdma(C, bitstream, SNR_dB)
    if nargin < 3
        SNR_dB = 20;
    end
    if ischar(C) || isstring(C)
        C = double(char(C)) - '0';
    end
    C = reshape(C, 1, []);
    chips_per_bit = 64;
    N_bits = length(bitstream);
    spreading_sequence = 2 * (mod(sum(C) + (1:chips_per_bit), 2) > 0.5) - 1;

    % Transmitter
    tx_signal = [];
    for i = 1:N_bits
        if bitstream(i) == 1
            tx_signal = [tx_signal, spreading_sequence];
        else
            tx_signal = [tx_signal, -spreading_sequence];
        end
    end

    % Add AWGN
    signal_power = mean(abs(tx_signal).^2);
    SNR_linear = 10^(SNR_dB / 10);
    noise_power = signal_power / SNR_linear;
    noise = sqrt(noise_power / 2) * randn(1, length(tx_signal));  % fixed to row vector
    rx_signal = tx_signal + noise;

    % Receiver
    rx_bits = zeros(1, N_bits);
    for i = 1:N_bits
        idx = (i-1)*chips_per_bit + 1 : i*chips_per_bit;
        segment = rx_signal(idx);
        corr = sum(segment .* spreading_sequence);
        rx_bits(i) = corr > 0;
    end

    success = all(rx_bits == bitstream);
end
