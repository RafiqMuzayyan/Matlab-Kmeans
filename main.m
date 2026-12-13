%% PROGRAM ANALISIS KESENJANGAN PENGGUNAAN INTERNET DI INDONESIA (2025)
% Metode Statistik Deskriptif dan K-Means Clustering (K = 3)
clear; clc; close all;

% --- 1. Konfigurasi File Input & Parameter ---
nama_file = 'data_internet.csv';  % Bisa .csv atau .xlsx
K = 3;

% --- 2. Membaca dan Membersihkan Data ---
[provinsi, U, R, data_dibuang] = baca_data(nama_file);

% --- 3. Menghitung Kesenjangan (Gi) dan Rata-Rata (Gbar) ---
[G, Gbar] = hitung_kesenjangan(U, R);

% --- 4. Menjalankan K-Means Manual ---
[cluster_raw, C_raw, iterasi, C_awal] = kmeans_manual(G, K);

% --- 5. Mengurutkan Cluster & Memberi Label (Rendah, Sedang, Tinggi) ---
[cluster_urut, C_urut, label_kategori] = urutkan_cluster(cluster_raw, C_raw);

% --- 6. Menampilkan Hasil & Menyimpan Tabel + Grafik ke Folder output/ ---
tampilkan_hasil(provinsi, U, R, G, Gbar, cluster_urut, C_urut, label_kategori, iterasi);

% --- 7. Pengujian & Pembandingan dengan Fungsi kmeans Bawaan MATLAB ---
uji_pembanding(provinsi, U, R, G, Gbar, cluster_urut, C_urut, C_awal, K, data_dibuang);