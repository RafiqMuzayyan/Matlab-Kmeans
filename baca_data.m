function [provinsi, U, R, data_dibuang] = baca_data(nama_file)
    if ~isfile(nama_file)
        error('File "%s" tidak ditemukan di folder kerja saat ini.', nama_file);
    end

    % Membaca file sebagai cell array agar aman terhadap header bertingkat & tanda '-'
    raw = readcell(nama_file);

    prov_list = strings(0, 1);
    U_list = [];
    R_list = [];

    for i = 1:size(raw, 1)
        nama_val = raw{i, 1};
        if ismissing(nama_val) || isempty(nama_val)
            continue;
        end

        nama_str = strtrim(string(nama_val));

        % Lewati baris header teks atau baris total INDONESIA
        if nama_str == "" || contains(upper(nama_str), "PROVINSI") || ...
           upper(nama_str) == "INDONESIA" || contains(upper(nama_str), "38 PROVINSI")
            continue;
        end

        u_val = konversi_angka(raw{i, 2});
        r_val = konversi_angka(raw{i, 3});

        % Lewati baris jika kedua kolom bukan data angka maupun tanda '-' (misal baris tahun 2025)
        if isnan(u_val) && isnan(r_val)
            continue;
        end
        if u_val == 2025 || r_val == 2025
            continue;
        end

        prov_list(end+1, 1) = nama_str; %#ok<AGROW>
        U_list(end+1, 1)    = u_val;    %#ok<AGROW>
        R_list(end+1, 1)    = r_val;    %#ok<AGROW>
    end

    % Identifikasi data tidak lengkap (NaN pada U atau R)
    idx_kosong = isnan(U_list) | isnan(R_list);
    data_dibuang = prov_list(idx_kosong);

    % Simpan hanya provinsi dengan data lengkap
    provinsi = prov_list(~idx_kosong);
    U = U_list(~idx_kosong);
    R = R_list(~idx_kosong);
end

function angka = konversi_angka(val)
    if isnumeric(val)
        angka = double(val);
    elseif ischar(val) || isstring(val)
        s = strtrim(string(val));
        if s == "-" || s == "" || strcmpi(s, "NaN")
            angka = NaN;
        else
            % Ganti koma desimal dengan titik jika format Indonesia
            s = replace(s, ",", ".");
            angka = str2double(s);
        end
    else
        angka = NaN;
    end
end