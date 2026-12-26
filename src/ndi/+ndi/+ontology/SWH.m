% Location: +ndi/+ontology/SWH.m
classdef SWH < ndi.ontology
% SWH - NDI Ontology object for Software Heritage identifiers (SWHIDs),
% e.g. 'swh:1:dir:d198bc9d7a6bcf6db04f476d29314f157507d505;origin=https://github.com/torvalds/linux/'.
%   Inherits from ndi.ontology and implements lookupTermOrID for SWHIDs.
%
%   A SWHID starts with 'swh:', so the whole identifier is the lookup
%   string. It is checked with the Software Heritage resolve API
%   (https://archive.softwareheritage.org/api/1/resolve/<SWHID>/), which
%   needs no key (anonymous requests are rate limited, and must carry a
%   User-Agent). The NAME is the software's origin (the repository URL)
%   when the SWHID carries an ';origin=' qualifier. A core SWHID (no
%   qualifiers) does not say where it came from, and the public API has
%   no lookup from an object to its origins, so its NAME is the core
%   SWHID itself. Writers that want a readable name should therefore
%   store the qualified SWHID (with ';origin=<repository URL>'), not the
%   core one. The DEFINITION names the object type
%   ('Software Heritage directory'). Lookup is by SWHID only.
%
%   Usage example:
%       [id, name] = ndi.ontology.lookup('swh:1:dir:d198bc9d7a6bcf6db04f476d29314f157507d505;origin=https://github.com/torvalds/linux/');
%       % name = 'https://github.com/torvalds/linux/'
%
%   See also: https://www.swhid.org/specification/v1.2/,
%             https://archive.softwareheritage.org/api/

    properties (Constant)
        RESOLVE_URL = 'https://archive.softwareheritage.org/api/1/resolve/';
    end

    methods
        function obj = SWH()
            % SWH - Constructor for the Software Heritage lookup object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a SWHID; TERM_OR_ID_OR_NAME is the
            %   part after 'swh:' ('1:rev:<sha1>[;qualifiers]').
            arguments
                obj (1,1) ndi.ontology.SWH %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            swhid = ndi.ontology.SWH.normalize(term_or_id_or_name);
            body = ndi.ontology.readWebText([ndi.ontology.SWH.RESOLVE_URL swhid '/'], 'SWH');
            [id, name, definition, synonyms] = ndi.ontology.SWH.parseResolve(body, swhid);
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function swhid = normalize(value)
            % NORMALIZE - The full SWHID ('swh:1:...') for VALUE, with or without 'swh:'.
            swhid = strtrim(char(value));
            if ~startsWith(swhid, 'swh:', 'IgnoreCase', true)
                swhid = ['swh:' swhid];
            end
            swhid = ['swh:' swhid(5:end)];
            if isempty(regexp(swhid, '^swh:[1-9]:(cnt|dir|rel|rev|snp):[0-9a-f]{40}(;(origin|visit|anchor|path|lines)=\S+)*$', 'once'))
                error('ndi:ontology:SWH:InvalidID', '"%s" is not a SWHID (swh:1:<type>:<40 hex digits>[;qualifiers]).', swhid);
            end
        end

        function [id, name, definition, synonyms] = parseResolve(body, swhid)
            % PARSERESOLVE - ID, name (origin), object type and synonyms from
            %   a resolve API response (text or decoded struct) for SWHID.
            %   Public so the parsing can be tested without the network.
            data = ndi.ontology.decodeWebJSON(body, 'SWH');
            if isfield(data, 'exception') || ~isfield(data, 'object_type')
                error('ndi:ontology:SWH:TermNotFound', '%s is not in the Software Heritage archive.', swhid);
            end
            id = swhid;
            core = regexp(swhid, '^[^;]+', 'match', 'once');
            name = '';
            if isfield(data, 'metadata') && isstruct(data.metadata) && isfield(data.metadata, 'origin')
                name = ndi.ontology.firstText(data.metadata.origin);
            end
            if isempty(name)
                name = core;
            end
            definition = ['Software Heritage ' ndi.ontology.firstText(data.object_type)];
            synonyms = {};
            if ~strcmp(core, swhid)
                synonyms = {core};
            end
        end
    end % methods (Static)
end % classdef SWH
