function list = textList(value)
% TEXTLIST - A decoded JSON value as a 1xN cell array of non-empty text.
%
%   LIST = ndi.ontology.textList(VALUE)
%
%   VALUE may be text, a cell array of text, or empty/[] (JSON null).
    if ischar(value) || isstring(value)
        list = cellstr(value);
    elseif iscell(value)
        list = value(cellfun(@(v) ischar(v) || isstring(v), value));
        list = cellfun(@char, list, 'UniformOutput', false);
    else
        list = {};
    end
    list = strtrim(reshape(list, 1, []));
    list = list(~cellfun('isempty', list));
end
