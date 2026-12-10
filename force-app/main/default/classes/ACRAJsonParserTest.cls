@isTest
private class ACRAJsonParserTest {

    @isTest
    static void testParseValidJson() {

        String jsonResponse =
            '{"overallRiskScore":72,' +
            '"overallRiskLevel":"High",' +
            '"explanation":"Contract has significant risks",' +
            '"identifiedClauses":[{"clauseName":"Payment"}],' +
            '"missingClauses":[{"clauseName":"Liability"}],' +
            '"complianceIssues":[{"issueName":"Privacy"}],' +
            '"recommendations":[{"recommendation":"Add liability protection"}]}';

        Test.startTest();

        List<ACRAJsonParserResponse> results =
            ACRAJsonParser.parseResponse(
                new List<String>{jsonResponse}
            );

        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals(72, results[0].overallRiskScore);
        System.assertEquals('High', results[0].overallRiskLevel);
        System.assertEquals(
            'Contract has significant risks',
            results[0].overallExplanation
        );

        System.assert(
            results[0].identifiedClausesJson.contains('Payment')
        );

        System.assert(
            results[0].missingClausesJson.contains('Liability')
        );

        System.assert(
            results[0].complianceIssuesJson.contains('Privacy')
        );

        System.assert(
            results[0].recommendationsJson.contains('Add liability protection')
        );
    }

    @isTest
    static void testBlankJson() {

        Test.startTest();

        List<ACRAJsonParserResponse> results =
            ACRAJsonParser.parseResponse(
                new List<String>{''}
            );

        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals(null, results[0].overallRiskScore);
    }
}