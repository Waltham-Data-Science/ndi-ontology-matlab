% Location: +ndi/+ontology/OpenMINDS.m
classdef OpenMINDS < ndi.ontology
% OpenMINDS - NDI Ontology object for openMINDS controlled-term instances,
% written 'openminds:<terminology>/<name>', e.g.
% 'openminds:technique/calciumImaging' or 'openminds:species/musMusculus'.
%   Inherits from ndi.ontology and implements lookupTermOrID for openMINDS
%   instances.
%
%   'openminds:<terminology>/<name>' stands for the instance @id
%   https://openminds.om-i.org/instances/<terminology>/<name> (did-schema
%   CURIE_lookups_meta.json, prefix 'openminds'). openMINDS serves no
%   lookup API at that address (it redirects to documentation), so the
%   instance is read from its JSON-LD file in the openMINDS_instances
%   repository (instances/latest/terminologies/<terminology>/<name>.jsonld,
%   or instances/latest/<folder>/<name>.jsonld for instances outside the
%   terminologies, such as contentTypes and licenses) at the commit REF.
%   REF is pinned to openMINDS_instances 3750716 (2026-10-21), the commit
%   did-schema read its openminds terms at; to read a newer release, move
%   REF (one constant) and re-run the tests. The NAME is
%   the instance's 'name'; DEFINITION is its 'definition', else its
%   'description'; SYNONYMS are its 'synonym' list. The file's @id must be
%   the instance asked for. Lookup is by ID only (a name would need a
%   listing of every terminology).
%
%   Usage example:
%       [id, name] = ndi.ontology.lookup('openminds:technique/calciumImaging');
%       % id = 'openminds:technique/calciumImaging', name = 'calcium imaging'
%
%   See also: https://github.com/openMetadataInitiative/openMINDS_instances

    properties (Constant)
        RAW_URL = 'https://raw.githubusercontent.com/openMetadataInitiative/openMINDS_instances/';
        % openMINDS_instances commit the instances are read at (did-schema read
        % its openminds terms at 3750716). Move this one constant to update.
        REF = '3750716764b9bec786c163be13b01570cf39500b';
        ID_BASE = 'https://openminds.om-i.org/instances/';
    end

    methods
        function obj = OpenMINDS()
            % OpenMINDS - Constructor for the openMINDS lookup object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up '<terminology>/<name>' (the part after 'openminds:').
            arguments
                obj (1,1) ndi.ontology.OpenMINDS %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            instancePath = ndi.ontology.OpenMINDS.normalize(term_or_id_or_name);
            base = [ndi.ontology.OpenMINDS.RAW_URL ndi.ontology.OpenMINDS.REF '/instances/latest/'];
            try
                body = ndi.ontology.readWebText([base 'terminologies/' instancePath '.jsonld'], 'OpenMINDS', '*/*');
            catch ME
                if ~strcmp(ME.identifier, 'ndi:ontology:OpenMINDS:NotFound'), rethrow(ME); end
                body = ndi.ontology.readWebText([base instancePath '.jsonld'], 'OpenMINDS', '*/*');
            end
            [id, name, definition, synonyms] = ndi.ontology.OpenMINDS.parseInstance(body, instancePath);
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function instancePath = normalize(value)
            % NORMALIZE - '<terminology>/<name>' from VALUE (an @id URL is accepted).
            instancePath = strtrim(char(value));
            instancePath = regexprep(instancePath, ['^' regexptranslate('escape', ndi.ontology.OpenMINDS.ID_BASE)], '');
            if isempty(regexp(instancePath, '^[A-Za-z]+/[A-Za-z0-9_.-]+$', 'once'))
                error('ndi:ontology:OpenMINDS:InvalidID', ...
                    '"%s" is not an openMINDS instance ID (<terminology>/<name>, e.g. technique/calciumImaging).', instancePath);
            end
        end

        function [id, name, definition, synonyms] = parseInstance(body, instancePath)
            % PARSEINSTANCE - ID, name, definition and synonyms from an
            %   openMINDS instance JSON-LD file (text or decoded struct).
            %   Public so the parsing can be tested without the network.
            data = ndi.ontology.decodeWebJSON(body, 'OpenMINDS');
            expected = [ndi.ontology.OpenMINDS.ID_BASE instancePath];
            if ~isfield(data, 'x_id') || ~strcmp(ndi.ontology.firstText(data.x_id), expected)
                error('ndi:ontology:OpenMINDS:TermNotFound', 'The openMINDS file read for %s is not that instance.', instancePath);
            end
            id = ['openminds:' instancePath];
            name = '';
            if isfield(data, 'name'), name = ndi.ontology.firstText(data.name); end
            if isempty(name)
                error('ndi:ontology:OpenMINDS:TermNotFound', 'openMINDS instance %s has no name.', instancePath);
            end
            definition = '';
            if isfield(data, 'definition'), definition = ndi.ontology.firstText(data.definition); end
            if isempty(definition) && isfield(data, 'description')
                definition = ndi.ontology.firstText(data.description);
            end
            synonyms = {};
            if isfield(data, 'synonym'), synonyms = ndi.ontology.textList(data.synonym); end
        end
    end % methods (Static)
end % classdef OpenMINDS
