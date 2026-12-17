%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Creating Table 7 of the manuscript.

%% Copyright (c) 2025, by
%% Mehdi Karimi
%% Levent Tuncel
%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


clearvars c A b cons;
%% Set up the required paths

scriptDir = fileparts(mfilename('fullpath'));
scriptDir_table = fileparts(scriptDir);

addpath(scriptDir_table);
addpath(scriptDir);

file_list = {
    'VL-Entr-1',
    'VL-Entr-2',
    'HPLin-Entr-1',
    'HPLinDer-Entr-1',
    'HPLinDer-pn-1',
    'Elem-Entr-10-2'
};

%% Table settings

table_num = 7;
num_columns = 3;
total_rows = numel(file_list);

%% Determine the rows to generate

if ~exist('selected_rows', 'var') || isequal(selected_rows, 0)

    row_indices = 1:total_rows;

    if exist('short_version', 'var') && short_version
        row_indices = 1:min(2,total_rows);
    end

else

    row_indices = selected_rows(:)';

    assert(all(row_indices >= 1 & ...
               row_indices <= total_rows & ...
               row_indices == floor(row_indices)), ...
           'Selected row number is outside the table range.');

end

%% Set up the output directory

if ~exist('scriptDir_table', 'var')
    scriptDir_table = fileparts(mfilename('fullpath'));
end

if ~exist('resultsDir', 'var')
    resultsDir = fullfile(scriptDir_table, 'Results');
end

if ~isfolder(resultsDir)
    mkdir(resultsDir);
end

%% Determine the output filename

base_filename = get_table_filename( ...
    table_num, row_indices, total_rows);

outfile = fullfile(resultsDir, [base_filename '.txt']);

fid = fopen(outfile, 'w');

assert(fid ~= -1, 'Unable to open the output file.');

fprintf(fid, '%% Table 7: Hyperbolic programming problems\n\n');

%% Storage for numerical results

results = NaN(total_rows, num_columns);
DDS_status = cell(total_rows, 1);

fprintf('\n====================================================\n');
fprintf('Table 7: Hyperbolic programming problems\n');
fprintf('====================================================\n');

%% Solve the selected problems

scriptDir = fileparts(mfilename('fullpath'));

for it = row_indices

    fprintf('\nTable 7, Paper Row %d of %d\n', ...
            it, total_rows);

    fprintf('Problem: %s\n', file_list{it});

    % Load the problem data
    outputFile = fullfile(scriptDir, ...
        'mat-files', [file_list{it} '.mat']);

    load(outputFile, 'c', 'A', 'b', 'cons');

    % Convert old SLP representations to the new format
    for k = 1:size(cons,1)

        if strcmp(cons{k,1}, 'HB')

            if strcmp(cons{k,4}, 'straight_line')

                cons{k,3} = slp_old2new( ...
                    cons{k,3}, length(cons{k,5}));

            end

        end

    end

    %% Solve the problem

    fprintf('Running DDS 3.0 ...\n');

    [x,y,info] = DDS(c,A,b,cons);

    % Store iteration count and running time
    results(it,1:2) = [info.iter, info.time];

    %% Report the objective value and solver status

    if info.status == 1

        obj_val = c(:)' * x(:);

        results(it,3) = obj_val;
        DDS_status{it} = 'Optimal';

        fprintf(fid, ...
            '%s & & & & %d/ %.1f & %.8e \\\\ \\hline\n', ...
            file_list{it}, info.iter, info.time, obj_val);

    else

        DDS_status{it} = sprintf('Status %d', info.status);

        fprintf(fid, ...
            '%s & & & & %d/ %.1f & %s \\\\ \\hline\n', ...
            file_list{it}, info.iter, info.time, DDS_status{it});

    end

end

fclose(fid);

%% Create MATLAB table

T7 = array2table(results(row_indices,:), ...
    'VariableNames', ...
    {'DDS Iterations', 'DDS Time (s)', 'Optimal Value'});

% Add problem names
T7 = addvars(T7, file_list(row_indices(:)), ...
    'Before', 1, ...
    'NewVariableNames', 'Problem');

% Add original manuscript row numbers
T7 = addvars(T7, row_indices(:), ...
    'Before', 1, ...
    'NewVariableNames', 'No.');

% Add solver status
T7.('DDS Status') = DDS_status(row_indices(:));

%% Display final results

fprintf('\n====================================================\n');
fprintf('Final results for Table 7\n');
fprintf('====================================================\n\n');

disp(T7);

%% Save the results

writetable(T7, fullfile(resultsDir, [base_filename '.csv']));

save(fullfile(resultsDir, [base_filename '.mat']), 'T7');

fprintf('\nResults saved in:\n%s\n', resultsDir);
fprintf('Output filename: %s\n', base_filename);




function polyS = slp_old2new(polyM, n)
% Convert old DDS SLP matrix [coef i j op] into new DDS struct format.
%
% INPUTS:
%   polyM : (m x 4) numeric matrix, each row [coef, i, j, op]
%   n     : number of variables (node ids 1..n are variables)
%
% OUTPUT:
%   polyS : struct array with fields: id, op, in, coef
%
% NOTES:
%   - Variables keep ids 1..n.
%   - The output node id of row k is n+k.
%   - This matches your helper:
%       poly(end+1).id = length(poly)+n;
%       idx = n + length(poly);

    if size(polyM,2) ~= 4
        error('polyM must be an m-by-4 matrix: [coef i j op].');
    end

    m = size(polyM,1);

    % Preallocate struct array (important for speed)
    polyS(m,1) = struct('id', [], 'op', '', 'in', [0 0], 'coef', []);

    for k = 1:m
        coef = polyM(k,1);
        i    = polyM(k,2);
        j    = polyM(k,3);
        opc  = polyM(k,4);

        % Map opcode numbers to strings
        switch opc
            case 11
                opstr = 'add';
            case 22
                opstr = 'sub';
            case 33
                opstr = 'mul';
            otherwise
                error('Unsupported opcode %g at row %d (expected 11/22/33).', opc, k);
        end

        polyS(k).id   = n + k;      % row k produces node id n+k
        polyS(k).op   = opstr;
        polyS(k).in   = [i, j];     % same ids as old format
        polyS(k).coef = coef;       % scalar coefficient
    end
end