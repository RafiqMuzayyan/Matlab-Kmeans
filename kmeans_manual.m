function [cluster, C, iterasi, C_awal] = kmeans_manual(G, K)
    n = length(G);

    % Penentuan centroid awal: [min, median, max] sesuai Bab II & III
    if K == 3
        C = [min(G); median(G); max(G)];
    else
        C = linspace(min(G), max(G), K)';
    end
    C_awal = C;

    cluster_lama = zeros(n, 1);
    cluster = zeros(n, 1);
    iterasi = 0;
    maks_iter = 1000;

    while iterasi < maks_iter
        iterasi = iterasi + 1;

        % 1. Hitung jarak setiap data terhadap masing-masing centroid: D(i,k) = |G(i) - C(k)|
        D = zeros(n, K);
        for i = 1:n
            for k = 1:K
                D(i, k) = abs(G(i) - C(k));
            end
            [~, cluster(i)] = min(D(i, :));
        end

        % 2. Perbarui centroid tiap cluster
        C_baru = zeros(K, 1);
        for k = 1:K
            anggota = G(cluster == k);
            if isempty(anggota)
                % Penanganan cluster kosong agar tidak terjadi pembagian dengan nol
                C_baru(k) = G(mod(k - 1, n) + 1);
            else
                C_baru(k) = mean(anggota);
            end
        end

        % 3. Cek konvergensi (apakah keanggotaan berubah)
        perubahan = any(cluster ~= cluster_lama);
        C = C_baru;

        if ~perubahan
            break;
        end
        cluster_lama = cluster;
    end
end