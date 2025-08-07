
function run_farfrr_sweep_combined_snr()
    thresholds = [0.7, 0.8, 0.9];  % Example thresholds
    SNR_dB_values = -45:5:10;
    N_trials = 100;
    N_bits = 64;
    M = 16;  % CSK symbol count

    FARs_cdma = zeros(length(SNR_dB_values), length(thresholds));
    FRRs_cdma = zeros(length(SNR_dB_values), length(thresholds));
    FARs_csk = zeros(length(SNR_dB_values), length(thresholds));
    FRRs_csk = zeros(length(SNR_dB_values), length(thresholds));

    for s = 1:length(SNR_dB_values)
        SNR_dB = SNR_dB_values(s);

        for t = 1:length(thresholds)
            threshold = thresholds(t);
            FAR_cdma_trials = zeros(1, N_trials);
            FRR_cdma_trials = zeros(1, N_trials);
            FAR_csk_trials = zeros(1, N_trials);
            FRR_csk_trials = zeros(1, N_trials);

            for trial = 1:N_trials
                challenge = char(randi([0 1], 1, 64) + '0');
                bitstream = randi([0 1], 1, N_bits);

                [~, ~, ~, FAR_cdma, FRR_cdma] = simulate_puf_cdma_with_farfrr(challenge, bitstream, SNR_dB, threshold);
                FAR_cdma_trials(trial) = FAR_cdma;
                FRR_cdma_trials(trial) = FRR_cdma;

                [~, ~, ~, FAR_csk, FRR_csk] = simulate_puf_csk_with_farfrr(challenge, bitstream, M, SNR_dB, threshold);
                FAR_csk_trials(trial) = FAR_csk;
                FRR_csk_trials(trial) = FRR_csk;
            end

            FARs_cdma(s,t) = mean(FAR_cdma_trials);
            FRRs_cdma(s,t) = mean(FRR_cdma_trials);
            FARs_csk(s,t) = mean(FAR_csk_trials);
            FRRs_csk(s,t) = mean(FRR_csk_trials);
        end
    end

    % Plot results
    figure;
    for t = 1:length(thresholds)
        subplot(2,1,1);
        plot(SNR_dB_values, FARs_cdma(:,t), '-o', 'LineWidth', 2); hold on;
        plot(SNR_dB_values, FARs_csk(:,t), '--s', 'LineWidth', 2);
        title('False Acceptance Rate (FAR)');
        xlabel('SNR (dB)'); ylabel('FAR'); grid on;
        legend_entries{t*2-1} = sprintf('CDMA FAR (th=%.2f)', thresholds(t));
        legend_entries{t*2}   = sprintf('CSK FAR (th=%.2f)', thresholds(t));

        subplot(2,1,2);
        plot(SNR_dB_values, FRRs_cdma(:,t), '-o', 'LineWidth', 2); hold on;
        plot(SNR_dB_values, FRRs_csk(:,t), '--s', 'LineWidth', 2);
        title('False Rejection Rate (FRR)');
        xlabel('SNR (dB)'); ylabel('FRR'); grid on;
    end

    subplot(2,1,1); legend(legend_entries, 'Location', 'northeast');
    subplot(2,1,2); legend(legend_entries, 'Location', 'northeast');
end
