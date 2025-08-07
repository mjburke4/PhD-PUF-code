
function run_snr_sweep_mc()
    % run_snr_sweep_mc - Evaluates BER vs. SNR for PUF-CDMA and PUF-CSK schemes

    SNR_dB_range = -30:2:10;
    num_trials = 100;
    bitstream_len = 128;
    M = 16;      % Number of CSK symbols
    L = 128;     % Length of CSK spreading codes (can be different than M)

    ber_csk = zeros(size(SNR_dB_range));
    ber_cdma = zeros(size(SNR_dB_range));

    for s = 1:length(SNR_dB_range)
        SNR = SNR_dB_range(s);
        total_errors_csk = 0;
        total_errors_cdma = 0;
        total_bits = 0;

        for t = 1:num_trials
            challenge = char(randi([0, 1], 1, 64) + '0');  % 64-bit challenge
            bitstream = randi([0, 1], 1, bitstream_len);

            % CSK
            codebook = generate_extended_codebook(M, L);
            [~, rx_bits_csk, ~] = simulate_puf_csk(challenge, bitstream, M, L, SNR);
            total_errors_csk = total_errors_csk + sum(rx_bits_csk ~= bitstream);

            % CDMA
            [~, rx_bits_cdma, ~] = simulate_puf_cdma(challenge, bitstream, SNR);
            total_errors_cdma = total_errors_cdma + sum(rx_bits_cdma ~= bitstream);

            total_bits = total_bits + bitstream_len;
        end

        ber_csk(s) = total_errors_csk / total_bits;
        ber_cdma(s) = total_errors_cdma / total_bits;
    end

    % Plotting
    figure;
    semilogy(SNR_dB_range, ber_cdma, '-o', 'DisplayName', 'PUF-CDMA');
    hold on;
    semilogy(SNR_dB_range, ber_csk, '-s', 'DisplayName', 'PUF-CSK');
    xlabel('SNR (dB)');
    ylabel('Bit Error Rate (BER)');
    title('BER vs. SNR for PUF-CDMA and PUF-CSK');
    legend;
    grid on;
end
