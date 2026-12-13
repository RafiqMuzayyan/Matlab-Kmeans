function [provinsi, U, R, data_dibuang] = baca_data(nama_file)
    if ~isfile(nama_file)
        error('File "%s" tidak ditemukan di folder kerja saat ini.', nama_file);
    end

    % Lewati 4 baris header BPS dan baca teks sebagai string skalar
    raw = readcell(nama_file, 'Delimiter', ',', 'NumHeaderLines', 4, 'TextType', 'string');

    prov_list = strings(0, 1);
    U_list = [];
    R_list = [];

    for i = 1:size(raw, 1)
        nama_val = raw{i, 1};
        if isempty(nama_val) || all(ismissing(nama_val))
            continue;
        end

        nama_str = strtrim(string(nama_val));

        % Abaikan baris agregat INDONESIA
        if nama_str == "" || upper(nama_str) == "INDONESIA"
            continue;
        end

        u_val = konversi_angka(raw{i, 2});
        r_val = konversi_angka(raw{i, 3});

        prov_list(end+1, 1) = nama_str; %#ok<AGROW>
        U_list(end+1, 1)    = u_val;    %#ok<AGROW>
        R_list(end+1, 1)    = r_val;    %#ok<AGROW>
    end

    % Pisahkan provinsi dengan data kosong (DKI JAKARTA)
    idx_kosong = isnan(U_list) | isnan(R_list);
    data_dibuang = prov_list(idx_kosong);

    % Ambil 37 provinsi dengan data lengkap
    provinsi = prov_list(~idx_kosong);
    U = U_list(~idx_kosong);
    R = R_list(~idx_kosong);
end

function angka = konversi_angka(val)
    if isempty(val) || all(ismissing(val))
        angka = NaN;
    elseif isnumeric(val)
        angka = double(val);
    elseif ischar(val) || isstring(val)
        s = strtrim(string(val));
        if s == "-" || s == "" || strcmpi(s, "NaN")
            angka = NaN;
        else
            s = replace(s, ",", ".");
            angka = str2double(s);
        end
    else
        angka = NaN;
    end
end