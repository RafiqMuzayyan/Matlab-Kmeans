function uji_pembanding(provinsi, U, R, G, Gbar, cluster_manual, C_manual, C_awal, K, data_dibuang)
    fprintf('\n==============================================================\n');
    fprintf('  HASIL PENGUJIAN DAN VERIFIKASI PROGRAM\n');
    fprintf('==============================================================\n');

    % --- Kasus Uji 1 & 2: Validasi Data Lengkap & Penghapusan Data Kosong ---
    fprintf('[Uji 1] Jumlah data valid      : %d provinsi (ekspektasi: 37)\n', length(provinsi));
    fprintf('[Uji 2] Provinsi data kosong   : %s (berhasil dikeluarkan, NaN pada G = %d)\n', ...
            strjoin(data_dibuang, ', '), sum(isnan(G)));

    % --- Pembanding 1: Cek Galat Perhitungan Manual (G & Gbar) ---
    G_cek = abs(U - R);
    Gbar_cek = mean(G_cek);
    err_G = max(abs(G - G_cek));
    err_Gbar = abs(Gbar - Gbar_cek);

    fprintf('[Uji 3] Max galat |Gi|         : %.2e (batas < 1e-6) -> %s\n', ...
            err_G, status_lulus(err_G < 1e-6));
    fprintf('[Uji 4] Galat |Gbar|           : %.2e (batas < 1e-6) -> %s\n', ...
            err_Gbar, status_lulus(err_Gbar < 1e-6));

    % --- Pembanding 2: Fungsi kmeans Bawaan MATLAB ---
    fprintf('\n[Uji 5] Pembandingan dengan fungsi kmeans bawaan MATLAB:\n');
    if exist('kmeans', 'file') == 2
        % Sesuai Bab III: K=3, Start=[min; median; max], Distance='sqeuclidean', Replicates=1
        [idx_matlab_raw, C_matlab_raw] = kmeans(G, K, ...
            'Start', C_awal(:), ...
            'Distance', 'sqeuclidean', ...
            'Replicates', 1);

        % Samakan urutan label berdasarkan centroid terkecil ke terbesar
        [cluster_matlab, C_matlab, ~] = urutkan_cluster(idx_matlab_raw, C_matlab_raw);

        sama_semua = all(cluster_manual == cluster_matlab);
        selisih_centroid = max(abs(C_manual - C_matlab));

        fprintf('   - Centroid Manual  : [%.4f, %.4f, %.4f]\n', C_manual(1), C_manual(2), C_manual(3));
        fprintf('   - Centroid MATLAB  : [%.4f, %.4f, %.4f]\n', C_matlab(1), C_matlab(2), C_matlab(3));
        fprintf('   - Selisih Centroid : %.2e\n', selisih_centroid);
        fprintf('   - Kesamaan Anggota : %d / %d provinsi sama -> %s\n', ...
                sum(cluster_manual == cluster_matlab), length(G), status_lulus(sama_semua));
    else
        fprintf('   [INFO] Statistics and Machine Learning Toolbox belum terpasang.\n');
        fprintf('   Fungsi bawaan "kmeans" tidak ditemukan sehingga Uji 5 dilewati.\n');
        fprintf('   Pasang toolbox via Home -> Add-Ons -> Get Add-Ons,\n');
        fprintf('   atau jalankan di MATLAB Online untuk menjalankan pembanding ini.\n');
    end
end

function s = status_lulus(kondisi)
    if kondisi
        s = 'LULUS';
    else
        s = 'TIDAK LULUS';
    end
end