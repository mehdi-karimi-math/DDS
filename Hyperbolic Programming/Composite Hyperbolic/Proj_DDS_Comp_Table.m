%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Projecting on a hyperbolicty cone using DDS.
%% Comparing DDS and Frank-Wolf

%% Copyright (c) 2025, by
%% Mehdi Karimi
%% Levent Tuncel
%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% By running this function, the code solves the projection problem as
% describes in the function hyper_proj_DDS using DDS. The hyperbolic
% polynomials are created using the composition operation.

clearvars Z A b cons;
%% Set up the required paths

scriptDir = fileparts(mfilename('fullpath'));
scriptDir_table = fileparts(scriptDir);

addpath(scriptDir_table);
addpath(scriptDir);



 NK=[  
      20   10 5;
      50   10 5;
      50   25 5;
      50   30 10;
      100  10 10;
      100  20 10;
      100  30 10;
      200  10 10 ;
      200  20 10 ;
      200  30 10;
      500  10 10;
      500  20 10;
      500  30 20;
      1000 10 10;
      1000 20 10;
      2000 10 10;
      2000 20 10;
      3000 10 10;
      3000 20 10;
      4000 10 10;
      4000 20 10
     ];

 %% Table settings

table_num = 4;
num_columns = 7;
total_rows = size(NK,1);

%% Determine the rows to generate

if ~exist('selected_rows', 'var') || isequal(selected_rows, 0)

    row_indices = 1:total_rows;

    % Generate a smaller table if short_version is enabled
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

%% Storage for numerical results

results = NaN(numel(row_indices), num_columns);

for r = 1:length(row_indices)

    it = row_indices(r);

    fprintf('\nGenerating paper row %d\n', it);

    n = NK(it,1);
    deg = NK(it,2);
    m = NK(it,3);

    fprintf('\nTable 4, Row %d of %d: n = %d, k = %d, m = %d\n', ...
            it, size(NK,1), n, deg, m);

    scriptDir = fileparts(mfilename('fullpath'));
    filename = fullfile(scriptDir, ...
                       sprintf('data_%d_%d_%d.mat', n, deg, m));

    load(filename, 'c', 'A', 'b', 'cons');

    fprintf('Running DDS 3.0 ...\n');

    [x,y,info] = DDS(c,A,b,cons);

    % Calculate the primal objective value
    obj_val = c(:)' * x(:);

    % Store numerical results
    results(it,:) = [n, deg, m, nchoosek(n,deg), ...
                     info.iter, info.time, obj_val];

    % Generate LaTeX row
    fprintf(fid, ...
        '(%d,%d) & %.1e & %d & %d & %.2f & %.8e \\\\ \\hline\n', ...
        results(it,[1,2,4,3,5,6,7]));

end

fclose(fid);

%% Create MATLAB table

T4 = array2table(results(row_indices,:), 'VariableNames', ...
    {'n', 'k', 'm', '# of monomials', ...
     'DDS Iterations', 'DDS Time (s)', ...
     'Optimal Value'});

% Add experiment numbers
T4 = addvars(T4, row_indices(:), ...
    'Before', 1, 'NewVariableNames', 'No.');

% Display the table
fprintf('\n====================================================\n');
fprintf('Final results for Table 4\n');
fprintf('====================================================\n\n');

disp(T4);

% Save CSV file
writetable(T4, ...
    fullfile(resultsDir, [base_filename '.csv']));

% Save MATLAB table
save(fullfile(resultsDir, [base_filename '.mat']), 'T4');