function [G, Gbar] = hitung_kesenjangan(U, R)
    % Menghitung kesenjangan tiap provinsi: Gi = |Ui - Ri|
    G = abs(U - R);

    % Menghitung rata-rata kesenjangan seluruh provinsi valid: Gbar = sum(Gi) / n
    n = length(G);
    Gbar = sum(G) / n;
end