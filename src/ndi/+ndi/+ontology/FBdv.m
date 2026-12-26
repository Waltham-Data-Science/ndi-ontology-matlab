% Location: +ndi/+ontology/FBdv.m
classdef FBdv < ndi.ontology
% FBdv - NDI Ontology object for the Drosophila Development Ontology (FBdv), such as larval stage
% (FBdv:00005336). Terms are OBO PURLs (http://purl.obolibrary.org/obo/FBdv_<ID>),
% IDs are eight digits.
%   Inherits from ndi.ontology and implements lookupTermOrID for FBdv.
%
%   See also: http://obofoundry.org/ontology/fbdv.html
%             https://www.ebi.ac.uk/ols4/ontologies/fbdv
%             https://bioregistry.io/registry/fbdv

    methods
        function obj = FBdv()
            % FBdv - Constructor for the FBdv ontology object.
            % Implicitly calls the superclass constructor ndi.ontology().
        end % constructor

        function [id, name, definition, synonyms] = lookupTermOrID(obj, term_or_id_or_name)
            % LOOKUPTERMORID - Looks up a term in the Drosophila Development Ontology (FBdv) by ID or name.
            %
            %   [ID, NAME, DEFINITION, SYNONYMS] = lookupTermOrID(OBJ, TERM_OR_ID_OR_NAME)
            %
            %   Overrides the base class method to provide specific lookup
            %   functionality for the FBdv ontology using the EBI OLS API via
            %   static helper methods from the ndi.ontology base class.
            %
            %   The input TERM_OR_ID_OR_NAME is the part of the original lookup string
            %   after the 'FBdv:' prefix has been removed (e.g., '00005336' or 'larval stage').
            %
            %   Example Usage (via dispatcher):
            %   [id, name] = ndi.ontology.lookup('FBdv:00005336'); % larval stage
            %   [id, name] = ndi.ontology.lookup('FBdv:larval stage');
            %
            %   See also: ndi.ontology.lookup (static dispatcher),
            %             ndi.ontology.preprocessLookupInput (static helper),
            %             ndi.ontology.searchOLSAndPerformIRILookup (static helper)
            arguments
                obj (1,1) ndi.ontology.FBdv %#ok<INUSA> (the lookup interface)
                term_or_id_or_name {mustBeText}
            end

            % Define ontology specifics for FBdv
            ontology_prefix = 'FBdv';
            ontology_name_ols = 'fbdv';

            % --- Step 1: Preprocess Input using Base Class Static Helper ---
            % Determines if input is ID or name, prepares OLS query parameters.
            try
                % Call static method using full class name qualification
                [search_query, search_field, lookup_type_msg, ~] = ...
                    ndi.ontology.preprocessLookupInput(term_or_id_or_name, ontology_prefix);
            catch ME
                baseME = MException('ndi:ontology:FBdv:PreprocessingError', ...
                     'Error preprocessing FBdv lookup input "%s".', term_or_id_or_name);
                baseME = addCause(baseME, ME);
                throw(baseME);
            end

            % --- Step 2: Perform Search and IRI Lookup using Base Class Static Helper ---
            % Performs OLS search, verifies unique result, gets IRI, looks up IRI details.
            try
                % Call static method using full class name qualification
                [id, name, definition, synonyms] = ...
                    ndi.ontology.searchOLSAndPerformIRILookup(...
                        search_query, search_field, ontology_name_ols, ontology_prefix, lookup_type_msg);
            catch ME
                 baseME = MException('ndi:ontology:FBdv:LookupFailed', ...
                     'FBdv lookup failed for %s.', lookup_type_msg);
                 baseME = addCause(baseME, ME);
                 throw(baseME);
            end

        end % function lookupTermOrID

    end % methods

end % classdef FBdv
