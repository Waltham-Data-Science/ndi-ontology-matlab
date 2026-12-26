% Location: +ndi/+ontology/NDICloud.m
classdef NDICloud < ndi.ontology
% NDICloud - NDI Ontology object for NDI Cloud objects, written
% 'ndicloud:<24 hex digits>', e.g. 'ndicloud:668b0539f13096e04f1feccd'.
%   Inherits from ndi.ontology and implements lookupTermOrID for NDI Cloud
%   dataset IDs.
%
%   The dataset record is read from the NDI Cloud API
%   (https://api.ndi-cloud.com/v1/datasets/<id>) anonymously. A lookup
%   never sends the user's NDI Cloud credentials, so only published
%   datasets are found: an unpublished dataset, and an organisation ID
%   (also written ndicloud:<id>), are reported as not found. The NAME is
%   the dataset's name; the DEFINITION is a short citation (contributors,
%   year, 'NDI Cloud'), never the abstract (Jess Haley, 2026-12-26;
%   ndi-ontology-matlab#23). The record has no publication date, so the
%   year is the year of its 'createdAt' (the year its DataCite DOI gives
%   as issued, for the dataset checked). The dataset's DOI is returned as
%   a synonym.
%
%   Usage example:
%       [id, name, ~, def] = ndi.ontology.lookup('ndicloud:668b0539f13096e04f1feccd');
%       % name = 'Dataset: Construction and Implementation of Carbon Fiber Microelectrode Arrays for Chronic and Acute In Vivo Recordings'
%       % def = 'Reikersdorfer K et al. (2024). NDI Cloud.'

    properties (Constant)
        API_URL = 'https://api.ndi-cloud.com/v1/';
    end

    methods
        function obj = NDICloud()
            % NDICloud - Constructor for the NDI Cloud lookup object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a published NDI Cloud dataset by its ID.
            arguments
                obj (1,1) ndi.ontology.NDICloud %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            oid = lower(strtrim(char(term_or_id_or_name)));
            if isempty(regexp(oid, '^[0-9a-f]{24}$', 'once'))
                error('ndi:ontology:NDICloud:InvalidID', '"%s" is not an NDI Cloud ID (24 hex digits).', oid);
            end
            try
                body = ndi.ontology.readWebText([ndi.ontology.NDICloud.API_URL 'datasets/' oid], 'NDICloud');
            catch ME
                if strcmp(ME.identifier, 'ndi:ontology:NDICloud:NotFound')
                    baseME = MException('ndi:ontology:NDICloud:TermNotFound', ...
                        'ndicloud:%s is not a published NDI Cloud dataset (organisations and unpublished datasets need signing in).', oid);
                    throw(addCause(baseME, ME));
                end
                rethrow(ME);
            end
            [id, name, definition, synonyms] = ndi.ontology.NDICloud.parseDataset(body, oid);
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function [id, name, definition, synonyms] = parseDataset(body, oid)
            % PARSEDATASET - ID, name, short citation and DOI from an NDI
            %   Cloud dataset record (text or decoded struct).
            %   Public so the parsing can be tested without the network.
            data = ndi.ontology.decodeWebJSON(body, 'NDICloud');
            if isfield(data, 'error') || ~isfield(data, 'name')
                error('ndi:ontology:NDICloud:TermNotFound', 'ndicloud:%s was not found.', oid);
            end
            id = ['ndicloud:' oid];
            name = ndi.ontology.firstText(data.name);
            authors = {};
            if isfield(data, 'contributors')
                people = ndi.ontology.structList(data.contributors);
                for k = 1:numel(people)
                    p = people{k};
                    last = ''; first = '';
                    if isfield(p, 'lastName'), last = ndi.ontology.firstText(p.lastName); end
                    if isfield(p, 'firstName'), first = ndi.ontology.firstText(p.firstName); end
                    a = strtrim([last ' ' ndi.ontology.DOI.initials(first)]);
                    if ~isempty(a), authors{end+1} = a; end %#ok<AGROW>
                end
            end
            year = '';
            if isfield(data, 'createdAt')
                year = regexp(ndi.ontology.firstText(data.createdAt), '^\d{4}', 'match', 'once');
            end
            definition = ndi.ontology.shortCitation(authors, year, 'NDI Cloud');
            synonyms = {};
            if isfield(data, 'doi')
                d = ndi.ontology.firstText(data.doi);
                if ~isempty(d), synonyms = {['doi:' regexprep(d, '^(https?://(dx\.)?doi\.org/|doi:)', '', 'ignorecase')]}; end
            end
        end
    end % methods (Static)
end % classdef NDICloud
