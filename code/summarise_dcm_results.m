function summarise_dcm_results(subid, model_file, outdir)

% ------------------------------------------------------------
% Summarise DCM model results for one subject
% Designed for datalad provenance execution
% ------------------------------------------------------------

fprintf('=== DCM SUMMARY START ===\n');

if ~exist(outdir,'dir')
    mkdir(outdir);
end

[~,model_name,~] = fileparts(model_file);

%% ----------------------------------------------------------------
% Load DCM
%% ----------------------------------------------------------------
S = load(model_file);

if isfield(S,'DCM')
    DCM = S.DCM;

elseif isfield(S,'curr_DCM')
    DCM = S.curr_DCM;

elseif isfield(S,'spDCM')
    DCM = S.spDCM;

else
    error('No DCM structure found in %s', model_file);
end

%% ----------------------------------------------------------------
% Extract metrics
%% ----------------------------------------------------------------
F  = DCM.F;                 % free energy
Ep = DCM.Ep;                % posterior expectations
Cp = DCM.Cp;                % covariance

A  = full(DCM.Ep.A);           % connectivity matrix
nodes = DCM.Y.name;

n = length(nodes);

%% Variance explained (if available)
var_exp = NaN;
if isfield(DCM,'R2')
    var_exp = DCM.R2;
end

%% ----------------------------------------------------------------
% Create figure (headless-safe)
%% ----------------------------------------------------------------
fig = figure('Visible','off');

imagesc(A);
axis square
colorbar
title(sprintf('DCM Connectivity — %s',subid),'Interpreter','none');

set(gca,'XTick',1:n,'XTickLabel',nodes,...
        'YTick',1:n,'YTickLabel',nodes);

xtickangle(45);

png_file = fullfile(outdir,...
    sprintf('spDCM_%s_connectivity.png',subid));

exportgraphics(fig,png_file,'Resolution',300);
close(fig);

%% ----------------------------------------------------------------
% Summary MAT
%% ----------------------------------------------------------------
summary.F = F;
summary.var_exp = var_exp;
summary.nodes = nodes;
summary.A = A;

mat_file = fullfile(outdir,...
    sprintf('spDCM_%s_summary.mat',subid));

save(mat_file,'summary','-v7');

%% ----------------------------------------------------------------
% JSON metadata
%% ----------------------------------------------------------------
meta.subject = subid;
meta.model_file = model_file;
meta.free_energy = F;
meta.variance_explained = var_exp;
meta.n_nodes = n;
meta.timestamp = char(datetime('now'));

json_file = fullfile(outdir,...
    sprintf('spDCM_%s_summary.json',subid));

fid = fopen(json_file,'w');
fprintf(fid,'%s',jsonencode(meta,'PrettyPrint',true));
fclose(fid);

fprintf('Saved outputs to %s\n', outdir);
fprintf('=== DCM SUMMARY DONE ===\n');

end
