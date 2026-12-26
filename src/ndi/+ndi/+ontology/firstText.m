function t = firstText(value)
% FIRSTTEXT - The first piece of text in a decoded JSON value.
%
%   T = ndi.ontology.firstText(VALUE)
%
%   VALUE may be text, a cell array (a JSON list; the first non-empty text
%   in it is taken) or empty/[] (JSON null). Returns '' when there is no
%   text.
    t = '';
    if ischar(value)
        t = strtrim(reshape(value, 1, []));
    elseif isstring(value)
        if ~isempty(value)
            t = strtrim(char(value(1)));
        end
    elseif iscell(value)
        for k = 1:numel(value)
            t = ndi.ontology.firstText(value{k});
            if ~isempty(t)
                return;
            end
        end
    end
end
