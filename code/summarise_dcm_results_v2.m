function summarise_dcm_results_v2(network, outdir, subjects)

fprintf('=== DCM SUMMARY V2 START ===\n');

model_dir = fullfile('dcm_output','dcm_models');

if ~exist(outdir,'dir')
    mkdir(outdir);
end

for i = 1:numel(subjects)

    subid = subjects{i};
    fprintf('Processing %s\n', subid);

    model_file = fullfile(model_dir, ...
        sprintf('spDCM_%s_%s_model.mat', subid, network));

    if ~isfile(model_file)
        fprintf('  -> missing model, skipping\n');
        continue
    end

    % --------------------------------------------------------
    % Load model
    % --------------------------------------------------------
    S = load(model_file);

    if isfield(S,'curr_DCM')
        DCM = S.curr_DCM;
    elseif isfield(S,'DCM')
        DCM = S.DCM;
    else
        warning('No DCM struct found for %s', subid);
        continue
    end

    % --------------------------------------------------------
    % Extract summary metrics
    % --------------------------------------------------------
    summary.subject = subid;
    summary.network = network;
    summary.F       = DCM.F;
    summary.n       = DCM.n;
    summary.v       = DCM.v;

    if isfield(DCM,'Ep')
        summary.mean_connectivity = mean(DCM.Ep.A(:));
    else
        summary.mean_connectivity = NaN;
    end

    % --------------------------------------------------------
    % Save JSON
    % --------------------------------------------------------
    json_file = fullfile(outdir, ...
        sprintf('spDCM_%s_summary.json', subid));

    fid = fopen(json_file,'w');
    fwrite(fid, jsonencode(summary,'PrettyPrint',true));
    fclose(fid);

% --------------------------------------------------------
% SAFE TABLE CREATION (DCM SUMMARY V2 — FIXED)
% --------------------------------------------------------

csv_file = fullfile(outdir, ...
    sprintf('spDCM_%s_summary.csv', subid));



% --------------------------------------------------------
% SAFE SUMMARY RECORD
% --------------------------------------------------------

rec = struct();

rec.subject = char(summary.subject);
rec.network = char(summary.network);

rec.F = double(summary.F);
rec.n = double(summary.n);
rec.v = double(summary.v);

mc = summary.mean_connectivity;

if isempty(mc)
    mc = NaN;
elseif ~isscalar(mc)
    mc = mean(mc(:),'omitnan');
end

rec.mean_connectivity = double(mc);

% --------------------------------------------------------
% STRUCT → TABLE (MOST ROBUST METHOD)
% --------------------------------------------------------

csv_file = fullfile(outdir, ...
    sprintf('spDCM_%s_summary.csv', subid));

fid = fopen(csv_file,'w');

fprintf(fid,'subject,network,F,n,v,mean_connectivity\n');
fprintf(fid,'%s,%s,%.10g,%d,%d,%.10g\n', ...
    rec.subject, ...
    rec.network, ...
    rec.F, ...
    rec.n, ...
    rec.v, ...
    rec.mean_connectivity);

fclose(fid);

end

fprintf('=== DCM SUMMARY V2 END ===\n');

end
