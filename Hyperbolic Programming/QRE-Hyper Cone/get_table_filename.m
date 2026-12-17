function filename = get_table_filename(table_num, row_indices, total_rows)

    % Generate a filename based on the selected table and rows.

    row_indices = row_indices(:)';

    if isequal(row_indices, 1:total_rows)

        % Complete table
        filename = sprintf('Table-%d', table_num);

    elseif isscalar(row_indices)

        % Single row
        filename = sprintf('Table-%d-Row-%d', ...
                           table_num, row_indices);

    elseif all(diff(row_indices) == 1)

        % Consecutive rows
        filename = sprintf('Table-%d-Rows-%d-to-%d', ...
                           table_num, ...
                           row_indices(1), row_indices(end));

    else

        % Nonconsecutive rows
        row_string = sprintf('-%d', row_indices);

        filename = sprintf('Table-%d-Rows%s', ...
                           table_num, row_string);

    end

end