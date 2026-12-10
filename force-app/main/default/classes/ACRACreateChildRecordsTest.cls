@isTest
private class ACRACreateChildRecordsTest {

    @isTest
    static void testCreateAndUpsertChildRecords() {

        // Create test Contract
        Contract__c contractRecord = new Contract__c(
            Name = 'ACRA Test Contract',
            Contract_Type__c = 'Vendor Contract',
            Party_A__c = 'Test Company A',
            Party_B__c = 'Test Company B',
            Start_Date__c = Date.newInstance(2026, 11, 15),
            End_Date__c = Date.newInstance(2027, 11, 15),
            Status__c = 'Draft'
        );

        insert contractRecord;

        // Prepare test JSON
        String identifiedJson =
            '[{"clauseName":"Payment Clause",' +
            '"clauseType":"Payment",' +
            '"evidence":"Payment terms identified",' +
            '"riskLevel":"High",' +
            '"riskScore":72,' +
            '"explanation":"Payment risk detected",' +
            '"riskType":"Financial",' +
            '"priority":"High"}]';

        String missingJson =
            '[{"clauseName":"Liability Clause",' +
            '"clauseType":"Liability",' +
            '"explanation":"Liability clause is missing"}]';

        String complianceJson =
            '[{"issueName":"Privacy Review",' +
            '"complianceType":"Privacy",' +
            '"requirement":"Privacy requirements",' +
            '"result":"Review Required",' +
            '"severity":"High",' +
            '"evidence":"Privacy review needed",' +
            '"concern":"Further review required"}]';

        String recommendationJson =
            '[{"recommendation":"Add liability protection",' +
            '"action":"Review liability terms",' +
            '"explanation":"Improve contract protection",' +
            '"priority":"High"}]';

        // Prepare request
        ACRACreateChildRecords.Request req =
            new ACRACreateChildRecords.Request();

        req.contractId = String.valueOf(contractRecord.Id);
        req.identifiedClausesJson = identifiedJson;
        req.missingClausesJson = missingJson;
        req.complianceIssuesJson = complianceJson;
        req.recommendationsJson = recommendationJson;

        Test.startTest();

        ACRACreateChildRecords.createRecords(
            new List<ACRACreateChildRecords.Request>{req}
        );

        // Call again to test duplicate prevention
        ACRACreateChildRecords.createRecords(
            new List<ACRACreateChildRecords.Request>{req}
        );

        Test.stopTest();

        // Verify Contract Clauses
        List<Contract_Clause__c> clauses = [
            SELECT Id, Name, Missing_Clause__c
            FROM Contract_Clause__c
            WHERE Contract__c = :contractRecord.Id
        ];

        System.assertEquals(2, clauses.size());

        // Verify Risk Analysis
        List<Risk_Analysis__c> risks = [
            SELECT Id, Name, Contract__c, Clause__c
            FROM Risk_Analysis__c
            WHERE Contract__c = :contractRecord.Id
        ];

        System.assertEquals(1, risks.size());
        System.assertNotEquals(null, risks[0].Clause__c);

        // Verify Compliance Checks
        List<Compliance_Check__c> checks = [
            SELECT Id, Name
            FROM Compliance_Check__c
            WHERE Contract__c = :contractRecord.Id
        ];

        System.assertEquals(1, checks.size());

        // Verify Recommendations
        List<Recommendation__c> recommendations = [
            SELECT Id, Name
            FROM Recommendation__c
            WHERE Contract__c = :contractRecord.Id
        ];

        System.assertEquals(1, recommendations.size());
    }
}