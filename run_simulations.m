% run_simulations.m - Wrapper to test both PUF-CSK (Hadamard) and PUF-CDMA

clear; clc;

% === Shared Parameters ===
M = 32;  % Number of CSK symbols (must be power of 2 for Hadamard)
L = 128;
N_bits_per_symbol = log2(M);
num_symbols = 4;
bitstream = randi([0 1], 1, num_symbols * N_bits_per_symbol);

% Challenge input (binary string)
challenge1 = '1010101010101010';
challenge2 = '1111000011110000';


% === Run PUF-CSK Forward ===
[tx_csk1, rx_bits_csk1, csk_success1] = simulate_puf_csk(challenge1, bitstream, M, L);
fprintf('PUF-CSK Forward Success: %d\n', csk_success1);

% === Run PUF-CSK Reverse ===
[tx_csk2, rx_bits_csk2, csk_success2] = simulate_puf_csk(challenge2, bitstream, M, L);
fprintf('PUF-CSK Reverse Success: %d\n', csk_success2);

% === Run PUF-CDMA Forward ===
[tx_cdma1, rx_bits_cdma1, cdma_success1] = simulate_puf_cdma(challenge1, bitstream);
fprintf('PUF-CDMA Forward Success: %d\n', cdma_success1);

% === Run PUF-CDMA Reverse ===
[tx_cdma2, rx_bits_cdma2, cdma_success2] = simulate_puf_cdma(challenge2, bitstream);
fprintf('PUF-CDMA Reverse Success: %d\n', cdma_success2);

% === Run SNR vs BER tests ===
run_snr_sweep_mc()

run_farfrr_sweep_combined_snr()