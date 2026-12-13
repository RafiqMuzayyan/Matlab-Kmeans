function [cluster_urut, C_urut, label_kategori] = urutkan_cluster(cluster_raw, C_raw)
    % Urutkan centroid dari terkecil ke terbesar
    [C_urut, urutan] = sort(C_raw, 'ascend');

    % Remapping indeks cluster agar 1 = Rendah, 2 = Sedang, 3 = Tinggi
    cluster_urut = zeros(size(cluster_raw));
    for k_baru = 1:length(urutan)
        k_lama = urutan(k_baru);
        cluster_urut(cluster_raw == k_lama) = k_baru;
    end

    % Pemetaan label teks
    nama_label = ["Rendah"; "Sedang"; "Tinggi"];
    label_kategori = strings(size(cluster_urut));
    for i = 1:length(cluster_urut)
        label_kategori(i) = nama_label(cluster_urut(i));
    end
end