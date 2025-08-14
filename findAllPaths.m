function all_paths = findAllPaths(graph, start, finish, max_path_length)
    queue = {[start]};
    all_paths = {};
%     max_path_length = 15;
    
    while ~isempty(queue)
        path = queue{1};
        queue(1) = [];
        
        if length(path) <= max_path_length && path(end) == finish && length(unique(path)) == length(path)
            all_paths{end+1} = path;
        elseif length(path) <= max_path_length && length(unique(path)) == length(path)
            neighbors = find(graph(path(end), :));
            for i = 1:length(neighbors)
                new_path = [path, neighbors(i)];
                queue{end+1} = new_path;
            end
        end
    end
end