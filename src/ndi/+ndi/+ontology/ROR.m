% Location: +ndi/+ontology/ROR.m
classdef ROR < ndi.ontology
% ROR - NDI Ontology object for the Research Organization Registry, e.g.
% 'ROR:05abbep66' (Brandeis University).
%   Inherits from ndi.ontology and implements lookupTermOrID for ROR IDs.
%
%   Records are read from the ROR API v2 (https://api.ror.org/v2/), which
%   needs no key. The NAME is the organisation's display name; its other
%   names, aliases and acronyms are the SYNONYMS. The DEFINITION is built
%   from the record's own fields: its types and location, e.g.
%   'Education and funder organization in Waltham, United States'.
%   A ROR ID is read directly; a name is searched and must match one
%   organisation's name exactly (ignoring case).
%
%   Usage example:
%       [id, name] = ndi.ontology.lookup('ROR:05abbep66');
%       % id = 'ROR:05abbep66', name = 'Brandeis University'
%       id = ndi.ontology.lookup('ROR:Brandeis University');
%       % id = 'ROR:05abbep66'
%
%   See also: https://ror.readme.io/v2/docs/rest-api

    properties (Constant)
        API_URL = 'https://api.ror.org/v2/organizations';
    end

    methods
        function obj = ROR()
            % ROR - Constructor for the ROR lookup object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a ROR ID ('05abbep66') or an organisation name.
            arguments
                obj (1,1) ndi.ontology.ROR %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            query = strtrim(char(term_or_id_or_name));
            query = regexprep(query, '^https?://ror\.org/', '', 'ignorecase');
            if isempty(query)
                error('ndi:ontology:ROR:EmptyInput', 'ROR lookup needs an ID or a name after "ROR:".');
            end
            if ndi.ontology.ROR.isRorId(query)
                body = ndi.ontology.readWebText([ndi.ontology.ROR.API_URL '/' lower(query)], 'ROR');
            else
                hits = ndi.ontology.readWebText(ndi.ontology.ROR.API_URL, 'ROR', ...
                    'application/json', {'query', query});
                body = ndi.ontology.ROR.exactNameMatch(hits, query);
            end
            [id, name, definition, synonyms] = ndi.ontology.ROR.parseOrganization(body);
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function tf = isRorId(value)
            % ISRORID - True if VALUE has the form of a ROR ID (0 + 6 characters + 2 digits).
            tf = ~isempty(regexp(lower(char(value)), '^0[a-hj-km-np-tv-z0-9]{6}[0-9]{2}$', 'once'));
        end

        function [id, name, definition, synonyms] = parseOrganization(body)
            % PARSEORGANIZATION - ID, display name, description and other
            %   names from a ROR v2 organization record (text or struct).
            %   Public so the parsing can be tested without the network.
            org = ndi.ontology.decodeWebJSON(body, 'ROR');
            if isfield(org, 'errors') || ~isfield(org, 'id') || ~isfield(org, 'names')
                error('ndi:ontology:ROR:TermNotFound', 'The ROR record was not found.');
            end
            id = ['ROR:' regexprep(ndi.ontology.firstText(org.id), '^https?://ror\.org/', '')];
            name = '';
            synonyms = {};
            names = ndi.ontology.structList(org.names);
            for k = 1:numel(names)
                v = ndi.ontology.firstText(names{k}.value);
                types = {};
                if isfield(names{k}, 'types'), types = ndi.ontology.textList(names{k}.types); end
                if isempty(name) && any(strcmp(types, 'ror_display'))
                    name = v;
                elseif ~isempty(v)
                    synonyms{end+1} = v; %#ok<AGROW>
                end
            end
            if isempty(name) && ~isempty(synonyms)
                name = synonyms{1};
                synonyms(1) = [];
            end
            synonyms = synonyms(~strcmpi(synonyms, name));
            definition = '';
            if isfield(org, 'types')
                types = ndi.ontology.textList(org.types);
                if ~isempty(types)
                    t = strjoin(types, ' and ');
                    definition = [upper(t(1)) t(2:end) ' organization'];
                end
            end
            place = {};
            if isfield(org, 'locations')
                locs = ndi.ontology.structList(org.locations);
                if ~isempty(locs) && isfield(locs{1}, 'geonames_details')
                    g = locs{1}.geonames_details;
                    if isfield(g, 'name'), place{end+1} = ndi.ontology.firstText(g.name); end
                    if isfield(g, 'country_name'), place{end+1} = ndi.ontology.firstText(g.country_name); end
                end
            end
            place = place(~cellfun('isempty', place));
            if ~isempty(place)
                if isempty(definition), definition = 'Organization'; end
                definition = [definition ' in ' strjoin(place, ', ')];
            end
        end

        function org = exactNameMatch(hits, label)
            % EXACTNAMEMATCH - The one organisation in a ROR search response
            %   (text or struct) with a name equal to LABEL, ignoring case.
            %   Raises ndi:ontology:ROR:TermNotFound for none and
            %   ndi:ontology:ROR:NotUnique for more than one.
            data = ndi.ontology.decodeWebJSON(hits, 'ROR');
            items = {};
            if isfield(data, 'items'), items = ndi.ontology.structList(data.items); end
            matches = {};
            for k = 1:numel(items)
                if ~isfield(items{k}, 'names'), continue; end
                names = ndi.ontology.structList(items{k}.names);
                values = cellfun(@(n) ndi.ontology.firstText(n.value), names, 'UniformOutput', false);
                if any(strcmpi(values, label))
                    matches{end+1} = items{k}; %#ok<AGROW>
                end
            end
            if isempty(matches)
                error('ndi:ontology:ROR:TermNotFound', 'No ROR organisation is named "%s".', label);
            elseif numel(matches) > 1
                error('ndi:ontology:ROR:NotUnique', '%d ROR organisations are named "%s".', numel(matches), label);
            end
            org = matches{1};
        end
    end % methods (Static)
end % classdef ROR
