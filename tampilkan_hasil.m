function tampilkan_hasil(provinsi, U, R, G, Gbar, cluster_urut, C_urut, label_kategori, iterasi)
    % Buat folder output jika belum ada
    folder_out = 'output';
    if ~exist(folder_out, 'dir')
        mkdir(folder_out);
    end

    % --- 1. Susun Tabel Hasil Kesenjangan & Cluster ---
    T_lengkap = table(provinsi, U, R, G, cluster_urut, label_kategori, ...
        'VariableNames', {'Provinsi', 'Perkotaan_Ui', 'Perdesaan_Ri', ...
                          'Kesenjangan_Gi', 'Cluster', 'Kategori'});

    % Urutkan tabel berdasarkan kesenjangan terbesar ke terkecil untuk analisis
    T_urut = sortrows(T_lengkap, 'Kesenjangan_Gi', 'descend');

    % Ringkasan Centroid dan Jumlah Anggota
    nama_kat = ["Rendah"; "Sedang"; "Tinggi"];
    jumlah_anggota = zeros(3, 1);
    daftar_anggota = strings(3, 1);
    for k = 1:3
        idx = (cluster_urut == k);
        jumlah_anggota(k) = sum(idx);
        daftar_anggota(k) = strjoin(provinsi(idx), ', ');
    end
    T_cluster = table((1:3)', nama_kat, round(C_urut, 4), jumlah_anggota, daftar_anggota, ...
        'VariableNames', {'No_Cluster', 'Kategori', 'Centroid', 'Jumlah_Provinsi', 'Anggota_Provinsi'});

    % --- 2. Tampilkan di Command Window ---
    fprintf('==============================================================\n');
    fprintf('  HASIL ANALISIS KESENJANGAN PENGGUNAAN INTERNET (2025)\n');
    fprintf('==============================================================\n');
    fprintf('Jumlah Provinsi Dianalisis (n) : %d provinsi\n', length(G));
    fprintf('Rata-Rata Kesenjangan (Gbar)   : %.4f poin persentase (%.2f)\n', Gbar, Gbar);
    [g_max, idx_max] = max(G);
    [g_min, idx_min] = min(G);
    fprintf('Kesenjangan Tertinggi          : %s (%.2f poin persentase)\n', provinsi(idx_max), g_max);
    fprintf('Kesenjangan Terendah           : %s (%.2f poin persentase)\n', provinsi(idx_min), g_min);
    fprintf('Iterasi K-Means Konvergen      : %d iterasi\n\n', iterasi);

    disp('--- Ringkasan Cluster (Urut Centroid Terkecil ke Terbesar) ---');
    disp(T_cluster(:, 1:4));

    disp('--- Tabel Kesenjangan Provinsi (Urut Terbesar ke Terkecil) ---');
    disp(T_urut);

    % --- 3. Simpan Tabel ke CSV dan Excel (.xlsx) ---
    writetable(T_urut, fullfile(folder_out, 'tabel_kesenjangan.csv'));
    writetable(T_cluster, fullfile(folder_out, 'tabel_cluster.csv'));

    file_xlsx = fullfile(folder_out, 'hasil_analisis_internet.xlsx');
    writetable(T_urut, file_xlsx, 'Sheet', 'Kesenjangan_Provinsi');
    writetable(T_cluster, file_xlsx, 'Sheet', 'Ringkasan_Cluster');

    % --- 4. Grafik 1: Grafik Batang Kesenjangan (Terbesar ke Terkecil) ---
    fig1 = figure('Name', 'Grafik Batang Kesenjangan Internet', ...
                  'Color', 'w', 'Position', [100, 50, 1000, 820]);

    % Warna per kategori: Rendah (biru), Sedang (oranye), Tinggi (merah)
    warna_kat = [0.20, 0.55, 0.78; ...
                 0.93, 0.60, 0.18; ...
                 0.82, 0.24, 0.24];

    % Urutkan dari bawah ke atas agar nilai terbesar berada di paling atas
    T_plot = flipud(T_urut);
    b = barh(T_plot.Kesenjangan_Gi, 'FaceColor', 'flat', 'EdgeColor', 'none');
    for i = 1:height(T_plot)
        b.CData(i, :) = warna_kat(T_plot.Cluster(i), :);
    end
    hold on;
    xline(Gbar, '--k', sprintf('Rata-rata (%.2f)', Gbar), ...
          'LineWidth', 1.4, 'LabelVerticalAlignment', 'bottom', 'FontWeight', 'bold');

    % Label nilai di ujung setiap batang
    for i = 1:height(T_plot)
        text(T_plot.Kesenjangan_Gi(i) + 0.6, i, sprintf('%.2f', T_plot.Kesenjangan_Gi(i)), ...
             'VerticalAlignment', 'middle', 'FontSize', 8, 'Color', [0.15 0.15 0.15]);
    end

    yticks(1:height(T_plot));
    yticklabels(T_plot.Provinsi);
    xlabel('Kesenjangan Penggunaan Internet (Poin Persentase)', 'FontWeight', 'bold');
    title('Kesenjangan Penggunaan Internet Perkotaan vs Perdesaan per Provinsi (2025)', ...
          'FontSize', 12, 'FontWeight', 'bold');
    xlim([0, max(G) + 7]);
    grid on;
    set(gca, 'FontSize', 8.5, 'Box', 'off', 'XGrid', 'on', 'YGrid', 'off');

    % Simpan PNG Resolusi Tinggi (300 DPI)
    exportgraphics(fig1, fullfile(folder_out, 'grafik_batang_kesenjangan.png'), 'Resolution', 300);

    % --- 5. Grafik 2: Sebaran Provinsi Berdasarkan Cluster ---
    fig2 = figure('Name', 'Sebaran Cluster Kesenjangan Internet', ...
                  'Color', 'w', 'Position', [150, 120, 950, 520]);
    hold on;

    for k = 1:3
        idx = (cluster_urut == k);
        % Plot titik provinsi pada sumbu X = indeks urut, Y = nilai kesenjangan
        x_pos = find(idx);
        scatter(x_pos, G(idx), 75, warna_kat(k, :), 'filled', ...
                'MarkerEdgeColor', [0.2 0.2 0.2], 'LineWidth', 0.6, ...
                'DisplayName', sprintf('%s (n=%d, C=%.2f)', nama_kat(k), sum(idx), C_urut(k)));
        % Garis horizontal posisi centroid
        yline(C_urut(k), ':', 'Color', warna_kat(k, :), 'LineWidth', 1.6, ...
              'HandleVisibility', 'off');
    end

    % Beri anotasi nama provinsi untuk cluster Tinggi (prioritas utama) & nilai ekstrem
    idx_tinggi = find(cluster_urut == 3);
    for j = 1:length(idx_tinggi)
        ii = idx_tinggi(j);
        text(ii - 0.8, G(ii), sprintf('%s (%.2f)', provinsi(ii), G(ii)), ...
             'HorizontalAlignment', 'right', 'FontSize', 8.5, 'FontWeight', 'bold', ...
             'Color', warna_kat(3, :));
    end

    xlabel('Indeks Provinsi (1 - 37)', 'FontWeight', 'bold');
    ylabel('Kesenjangan Penggunaan Internet G_i (Poin Persentase)', 'FontWeight', 'bold');
    title('Pengelompokan Provinsi Berdasarkan K-Means Clustering (K = 3)', ...
          'FontSize', 12, 'FontWeight', 'bold');
    legend('Location', 'northwest', 'Box', 'on', 'FontSize', 9.5);
    xlim([0, length(G) + 2]);
    ylim([0, max(G) + 8]);
    grid on;
    set(gca, 'FontSize', 9.5, 'Box', 'off');

    exportgraphics(fig2, fullfile(folder_out, 'grafik_sebaran_cluster.png'), 'Resolution', 300);

    fprintf('\nSemua tabel (.csv, .xlsx) dan grafik (.png 300 DPI) tersimpan di folder "%s/".\n', folder_out);
end