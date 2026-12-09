% Location: +ndi/+ontology/DCAT.m
classdef DCAT < ndi.ontology
% DCAT - NDI Ontology object for the W3C Data Catalog Vocabulary
%   (https://www.w3.org/TR/vocab-dcat-3/), namespace http://www.w3.org/ns/dcat#.
%   A term is identified as the vocabulary names it, dcat:<localName>, which
%   resolves to http://www.w3.org/ns/dcat#<localName>; NAME is its rdfs:label
%   and DEFINITION its skos:definition (DCAT version 3).
%
%   DCAT is a W3C vocabulary, not an OBO ontology, and NDI uses a fixed few
%   of its terms, so the names and definitions are held here (as
%   ndi.ontology.PROV holds PROV-O's). Registered for dcat:contactPoint, the
%   variable of the openMINDS dataset-citation field `support channel`
%   (did-schema docs/plans/did_v2_go_forward_class_audit.md [support channel
%   is a contact point], Jess Haley, 2026-12-08).
%
%   See also: ndi.ontology.PROV, ndi.ontology.DCTERMS

    properties (Constant)
        % local name, rdfs:label, definition
        TERMS = { ...
                'contactPoint', 'contact point', 'Relevant contact information for the catalogued resource. Use of vCard is recommended.'};
    end

    methods
        function obj = DCAT()
            % DCAT - Constructor for the DCAT ontology object.
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a DCAT term by local name or label.
            %
            %   [ID, NAME, DEFINITION, SYNONYMS] = lookupTermOrID(OBJ, TERM)
            %
            %   TERM is the part after the 'dcat:' prefix: the local name
            %   ('contactPoint') or the label ('contact point'), in any case,
            %   with or without spaces or underscores. ID is always
            %   'dcat:<localName>'; NAME is the rdfs:label; SYNONYMS holds the
            %   term's IRI.
            %
            %   Example Usage (via dispatcher):
            %   [id, name] = ndi.ontology.lookup('dcat:contactPoint');
            arguments
                obj (1,1) ndi.ontology.DCAT %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end
            k = ndi.ontology.DCAT.find(term_or_id_or_name);
            if isempty(k)
                error('ndi:ontology:DCAT:LookupFailed', ...
                    'DCAT lookup failed: "%s" is not one of the DCAT terms NDI holds.', ...
                    char(term_or_id_or_name));
            end
            T = ndi.ontology.DCAT.TERMS;
            id = ['dcat:' T{k, 1}];
            name = T{k, 2};
            definition = T{k, 3};
            synonyms = {['http://www.w3.org/ns/dcat#' T{k, 1}]};
        end % function lookupTermOrID
    end % methods

    methods (Static)
        function k = find(term)
            % FIND - The row of TERMS that TERM names, or [] if none.
            %   Case, spaces and underscores do not distinguish one term
            %   from another, so 'contactPoint', 'contact point' and
            %   'CONTACT_POINT' are the same term.
            arguments
                term {mustBeText}
            end
            T = ndi.ontology.DCAT.TERMS;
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

end % classdef DCAT
