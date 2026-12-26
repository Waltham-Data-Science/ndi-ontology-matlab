% Location: +ndi/+ontology/AllenCCFv3.m
classdef AllenCCFv3 < ndi.ontology
% AllenCCFv3 - NDI Ontology object for brain regions of the Allen Mouse
% Brain Common Coordinate Framework v3, written 'allen_ccf_v3:<id>', e.g.
% 'allen_ccf_v3:385' (Primary visual area).
%   Inherits from ndi.ontology and implements lookupTermOrID for CCF v3
%   structures.
%
%   The IDs are the integer structure IDs of the Allen adult mouse brain
%   structure graph (structure graph 1), the graph the CCF v3 annotation
%   volumes label. Records are read from the Allen Brain Atlas API (RMA
%   queries on model Structure at https://api.brain-map.org/api/v2/),
%   restricted to graph 1, so a structure ID from another Allen atlas
%   (e.g. 12345, a developing-mouse structure) is not found. A name is
%   matched exactly (ignoring case), then as an acronym ('VISp'). The
%   acronym is returned as the synonym. Allen structures have no
%   definitions, so DEFINITION is empty.
%
%   Usage example:
%       [id, name, ~, ~, syn] = ndi.ontology.lookup('allen_ccf_v3:385');
%       % id = 'allen_ccf_v3:385', name = 'Primary visual area', syn = {'VISp'}
%       id = ndi.ontology.lookup('allen_ccf_v3:VISp');   % 'allen_ccf_v3:385'
%
%   See also: https://help.brain-map.org/display/api/Atlas+Drawings+and+Ontologies

    properties (Constant)
        QUERY_URL = 'https://api.brain-map.org/api/v2/data/query.json';
        STRUCTURE_GRAPH = 1; % adult mouse brain (the CCF v3 structure graph)
    end

    methods
        function obj = AllenCCFv3()
            % AllenCCFv3 - Constructor for the Allen CCF v3 lookup object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a CCF v3 structure by ID, name or acronym.
            arguments
                obj (1,1) ndi.ontology.AllenCCFv3 %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            query = strtrim(char(term_or_id_or_name));
            if isempty(query)
                error('ndi:ontology:AllenCCFv3:EmptyInput', 'allen_ccf_v3 lookup needs an ID, a name or an acronym.');
            end
            if any(ismember(query, '''[]*'))
                % RMA criteria are quoted and bracketed, and '*' is an RMA wildcard
                error('ndi:ontology:AllenCCFv3:InvalidInput', 'Structure names with quotes, brackets or ''*'' are not looked up: "%s".', query);
            end
            if ~isempty(regexp(query, '^\d+$', 'once'))
                body = ndi.ontology.AllenCCFv3.structures(sprintf('[id$eq%s]', query));
                [id, name, definition, synonyms] = ndi.ontology.AllenCCFv3.parseStructures(body, query);
            else
                body = ndi.ontology.AllenCCFv3.structures(sprintf('[name$il''%s'']', query));
                try
                    [id, name, definition, synonyms] = ndi.ontology.AllenCCFv3.parseStructures(body, query);
                catch ME
                    if ~strcmp(ME.identifier, 'ndi:ontology:AllenCCFv3:TermNotFound'), rethrow(ME); end
                    body = ndi.ontology.AllenCCFv3.structures(sprintf('[acronym$eq''%s'']', query));
                    [id, name, definition, synonyms] = ndi.ontology.AllenCCFv3.parseStructures(body, query);
                end
            end
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function body = structures(criterion)
            % STRUCTURES - The RMA response for structures of graph 1 matching CRITERION.
            criteria = sprintf('model::Structure,rma::criteria,[graph_id$eq%d],%s', ...
                ndi.ontology.AllenCCFv3.STRUCTURE_GRAPH, criterion);
            body = ndi.ontology.readWebText(ndi.ontology.AllenCCFv3.QUERY_URL, 'AllenCCFv3', ...
                'application/json', {'criteria', criteria});
        end

        function [id, name, definition, synonyms] = parseStructures(body, query)
            % PARSESTRUCTURES - ID, name and acronym of the one structure in an
            %   RMA response (text or decoded struct). QUERY names the errors.
            %   Public so the parsing can be tested without the network.
            data = ndi.ontology.decodeWebJSON(body, 'AllenCCFv3');
            if ~isfield(data, 'success') || ~isequal(data.success, true) || ~isfield(data, 'msg')
                error('ndi:ontology:AllenCCFv3:APIError', 'The Allen API did not answer the query for "%s".', query);
            end
            rows = ndi.ontology.structList(data.msg);
            if isempty(rows)
                error('ndi:ontology:AllenCCFv3:TermNotFound', ...
                    'No structure of the Allen CCF v3 (structure graph 1) matches "%s".', query);
            elseif numel(rows) > 1
                error('ndi:ontology:AllenCCFv3:NotUnique', '%d Allen CCF v3 structures match "%s".', numel(rows), query);
            end
            s = rows{1};
            if isfield(s, 'graph_id') && ~isequal(s.graph_id, ndi.ontology.AllenCCFv3.STRUCTURE_GRAPH)
                error('ndi:ontology:AllenCCFv3:TermNotFound', 'Structure "%s" is not in the CCF v3 structure graph.', query);
            end
            id = sprintf('allen_ccf_v3:%d', s.id);
            name = ndi.ontology.firstText(s.name);
            definition = '';
            synonyms = {};
            if isfield(s, 'acronym')
                synonyms = ndi.ontology.textList(s.acronym);
            end
        end
    end % methods (Static)
end % classdef AllenCCFv3
