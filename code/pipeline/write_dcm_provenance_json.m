function write_dcm_provenance_json( ...
    json_file, subject_id, network_name, input_file, ...
    output_model_file, A_matrix, pars)

% Write lightweight provenance metadata for a fitted DCM.
% No changes to scientific estimation or model specification.

fprintf('Writing DCM provenance JSON:\n%s\n', json_file);

meta = struct();

meta.subject = subject_id;
meta.network = network_name;
meta.input_file = input_file;
meta.output_model = output_model_file;
meta.timestamp = datestr(now, 31);
meta.working_directory = pwd;

meta.matlab.version = version;
meta.matlab.release = version('-release');

% Avoid invoking SPM initialization during metadata writing.
meta.spm.function_path = which('spm_dcm_fmri_csd');

meta.model.A_matrix_size = size(A_matrix);
meta.model.A_matrix = A_matrix;

meta.parameters.TR = pars(1);
meta.parameters.TE = pars(2);

json_text = jsonencode(meta, 'PrettyPrint', true);

[fid, msg] = fopen(json_file, 'w');

if fid == -1
    error('Cannot create JSON file %s: %s', json_file, msg);
end

cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '%s\n', json_text);

fprintf('JSON written successfully.\n');

end
