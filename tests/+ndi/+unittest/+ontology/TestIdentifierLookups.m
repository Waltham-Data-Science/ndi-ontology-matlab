classdef TestIdentifierLookups < matlab.unittest.TestCase
    % TestIdentifierLookups - Live lookups of the identifier prefixes added
    %   for ndi-ontology-matlab#23, through ndi.ontology.lookup: the name is
    %   the title, person or organisation, and the definition of a
    %   publication or dataset is a short citation (authors, year, venue),
    %   not the abstract. Requires an internet connection, as
    %   TestOntologyLookup does (whose ontology_lookup_tests.json holds the
    %   ID and name cases for these prefixes and the OLS ones).

    methods (Test)

        function testDoiDefinitionIsACitation(testCase)
            ndi.ontology.clearCache();
            [id, ~, prefix, def] = ndi.ontology.lookup('doi:10.1021/bi981215c');
            testCase.verifyEqual(id, 'doi:10.1021/bi981215c');
            testCase.verifyEqual(prefix, 'doi');
            testCase.verifyEqual(def, 'Phale PS et al. (1998). Biochemistry.');
        end

        function testPubMedDefinitionAndSynonyms(testCase)
            ndi.ontology.clearCache();
            [id, ~, ~, def, syn] = ndi.ontology.lookup('PMID:9843370');
            testCase.verifyEqual(id, 'PMID:9843370');
            testCase.verifyEqual(def, 'Phale PS et al. (1998). Biochemistry.');
            testCase.verifyTrue(any(strcmp(syn, 'doi:10.1021/bi981215c')), strjoin(syn, ', '));
        end

        function testPmcDefinition(testCase)
            ndi.ontology.clearCache();
            [~, ~, ~, def, syn] = ndi.ontology.lookup('PMCID:PMC3159421');
            testCase.verifyEqual(def, 'Maloney C (2011). Balisage Ser Markup Technol.');
            testCase.verifyTrue(any(strcmp(syn, 'PMID:21866248')), strjoin(syn, ', '));
        end

        function testRorNameAndId(testCase)
            ndi.ontology.clearCache();
            [id, name] = ndi.ontology.lookup('ROR:Brandeis University');
            testCase.verifyEqual(id, 'ROR:05abbep66');
            testCase.verifyEqual(name, 'Brandeis University');
        end

        function testAllenAcronymIsASynonym(testCase)
            ndi.ontology.clearCache();
            [id, name, ~, ~, syn] = ndi.ontology.lookup('allen_ccf_v3:385');
            testCase.verifyEqual(id, 'allen_ccf_v3:385');
            testCase.verifyEqual(name, 'Primary visual area');
            testCase.verifyEqual(syn, {'VISp'});
        end

        function testNdiCloudDataset(testCase)
            ndi.ontology.clearCache();
            [~, ~, ~, def, syn] = ndi.ontology.lookup('ndicloud:668b0539f13096e04f1feccd');
            testCase.verifyEqual(def, 'Reikersdorfer K et al. (2024). NDI Cloud.');
            testCase.verifyEqual(syn, {'doi:10.63884/ndic.2026.xmftdifb'});
        end

        function testOpenMindsSpeciesDefinition(testCase)
            ndi.ontology.clearCache();
            [id, name, ~, def] = ndi.ontology.lookup('openminds:species/musMusculus');
            testCase.verifyEqual(id, 'openminds:species/musMusculus');
            testCase.verifyEqual(name, 'Mus musculus');
            testCase.verifyTrue(contains(def, 'house mouse'), def);
        end

        function testInvalidIdsFailWithoutARequest(testCase)
            ndi.ontology.clearCache();
            testCase.verifyError(@() ndi.ontology.lookup('doi:Structural biology of HIV'), ?MException);
            testCase.verifyError(@() ndi.ontology.lookup('ORCID:Josiah Carberry'), ?MException);
            testCase.verifyError(@() ndi.ontology.lookup('ndicloud:not-an-id'), ?MException);
            testCase.verifyError(@() ndi.ontology.lookup('openminds:calcium imaging'), ?MException);
        end

    end
end
