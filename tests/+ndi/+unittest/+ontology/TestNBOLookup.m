classdef TestNBOLookup < matlab.unittest.TestCase
    % TestNBOLookup - NBO:<ID> resolves through ndi.ontology.NBO (the Neuro
    %   Behavior Ontology, served by OLS4, OBO PURL IRIs
    %   http://purl.obolibrary.org/obo/NBO_<seven digits>). did-schema's
    %   term registry writes NBO:0000444 "eye movement" as an observation
    %   variable (Jess Haley, 2026-12-22 [terms for the library's
    %   comparison examples]).

    methods (Test)

        function testRegistryTerm(testCase)
            ndi.ontology.clearCache();
            [id, name, prefix] = ndi.ontology.lookup('NBO:0000444');
            testCase.verifyEqual(id, 'NBO:0000444');
            testCase.verifyEqual(name, 'eye movement');
            testCase.verifyEqual(prefix, 'NBO');
        end

        function testDefinitionIsRead(testCase)
            % NBO:0000444 has no definition in OLS; the root term has one.
            ndi.ontology.clearCache();
            [id, name, prefix, def] = ndi.ontology.lookup('NBO:0000313');
            testCase.verifyEqual(id, 'NBO:0000313');
            testCase.verifyEqual(name, 'behavior process');
            testCase.verifyEqual(prefix, 'NBO');
            testCase.verifyTrue(contains(def, 'The action, reaction, or performance of an organism'), def);
        end

        function testNameLookupGivesTheSameId(testCase)
            % OLS returns several labels containing "eye movement" (rapid eye
            % movement sleep, eyelid movement, ...); only the exact label matches.
            ndi.ontology.clearCache();
            id = ndi.ontology.lookup('NBO:eye movement');
            testCase.verifyEqual(id, 'NBO:0000444');
        end

        function testUnknownTermsFail(testCase)
            ndi.ontology.clearCache();
            testCase.verifyError(@() ndi.ontology.lookup('NBO:NoSuchBehavior'), ?MException);
            testCase.verifyError(@() ndi.ontology.lookup('NBO:9999999'), ?MException);
        end

    end
end
