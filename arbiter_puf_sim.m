% === Simulated Arbiter PUF function ===
function R = arbiter_puf_sim(C, N)
    persistent A;
    if ischar(C) || isstring(C)
        C_vec = double(char(C(:))) - '0';
    else
        C_vec = double(C(:));
    end

    C_vec = C_vec(:);  % Ensure column
    if isempty(A) || size(A, 1) ~= length(C_vec)
        rng(42); % Fixed seed for reproducibility
        A = randn(length(C_vec), N);  % Fixed secret matrix
    end
    R = double((A' * C_vec) > 0);
end