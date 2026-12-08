% Location: +ndi/+ontology/DCTERMS.m
classdef DCTERMS < ndi.ontology
% DCTERMS - NDI Ontology object for DCMI Metadata Terms
%   (https://www.dublincore.org/specifications/dublin-core/dcmi-terms/), the
%   Dublin Core terms namespace http://purl.org/dc/terms/. A term is
%   identified as the vocabulary names it, dcterms:<localName>, which
%   resolves to http://purl.org/dc/terms/<localName>; NAME is its rdfs:label
%   and DEFINITION its rdfs:comment (DCMI Metadata Terms, 2020-01-20).
%
%   DCMI Terms is a W3C-style vocabulary, not an OBO ontology, and NDI uses a
%   fixed few of its terms, so the names and definitions are held here (as
%   ndi.ontology.PROV holds PROV-O's). Registered for
%   dcterms:bibliographicCitation, the variable of the openMINDS
%   dataset-citation field `how to cite` (did-schema
%   docs/plans/did_v2_go_forward_class_audit.md [how to cite is a
%   bibliographic citation], Jess Haley, 2026-12-08).
%
%   See also: ndi.ontology.PROV

    properties (Constant)
        % local name, rdfs:label, rdfs:comment
        TERMS = { ...
                'bibliographicCitation', 'Bibliographic Citation', 'A bibliographic reference for the resource.'};
    end

    methods
        function obj = DCTERMS()
            % DCTERMS - Constructor for the DCTERMS ontology object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a DCMI term by local name or label.
            %
            %   [ID, NAME, DEFINITION, SYNONYMS] = lookupTermOrID(OBJ, TERM)
            %
            %   TERM is the part after the 'dcterms:' prefix: the local name
            %   ('bibliographicCitation') or the label ('Bibliographic
            %   Citation'), in any case, with or without spaces or
            %   underscores. ID is always 'dcterms:<localName>'; NAME is the
            %   rdfs:label; SYNONYMS holds the term's IRI.
            %
            %   Example Usage (via dispatcher):
            %   [id, name] = ndi.ontology.lookup('dcterms:bibliographicCitation');
            arguments
                obj (1,1) ndi.ontology.DCTERMS %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            k = ndi.ontology.DCTERMS.find(term_or_id_or_name);
            if isempty(k)
                error('ndi:ontology:DCTERMS:LookupFailed', ...
                    'DCTERMS lookup failed: "%s" is not one of the DCMI terms NDI holds.', ...
                    char(term_or_id_or_name));
            end
            T = ndi.ontology.DCTERMS.TERMS;
            id = ['dcterms:' T{k, 1}];
            name = T{k, 2};
            definition = T{k, 3};
            synonyms = {['http://purl.org/dc/terms/' T{k, 1}]};
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function k = find(term)
            % FIND - The row of TERMS that TERM names, or [] if none.
            %   Case, spaces and underscores do not distinguish one term
            %   from another, so 'bibliographicCitation', 'Bibliographic
            %   Citation' and 'BIBLIOGRAPHIC_CITATION' are the same term.
            arguments
                term {mustBeText}
            end
            T = ndi.ontology.DCTERMS.TERMS;
            key = regexprep(lower(strtrim(char(term))), '[\s_]+', '');
            k = [];
            if isempty(key), return; end
            for r = 1:size(T, 1)
                if strcmpi(key, T{r, 1}) || strcmpi(key, regexprep(lower(T{r, 2}), '[\s_]+', ''))
                    k = r;
                    return;
                end
            end
        end
    end % methods (Static)

end % classdef DCTERMS
