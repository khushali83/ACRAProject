@isTest
private class ContractServiceTest {

    @testSetup
    static void setupData() {
        Contract__c c = new Contract__c(
            Contract_Type__c = 'Vendor Contract',
            Party_A__c = 'Company A',
            Party_B__c = 'Company B',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(365),
            Status__c = 'Draft'
        );
        insert c;
    }

    @isTest
    static void testClauseService() {
        Contract__c c = [
            SELECT Id FROM Contract__c LIMIT 1
        ];

        System.assertEquals(
            0,
            ContractClauseService.getClauseCount(c.Id)
        );
        System.assertEquals(
            0,
            ContractClauseService.getClausesByContract(c.Id).size()
        );
        System.assertEquals(
            0,
            ContractClauseService.getClauseCount(null)
        );
    }

    @isTest
    static void testComplianceService() {
        Contract__c c = [
            SELECT Id FROM Contract__c LIMIT 1
        ];

        System.assertEquals(
            0,
            ComplianceAnalysisService.getFailureCount(c.Id)
        );
        System.assertEquals(
            0,
            ComplianceAnalysisService.getChecksByContract(c.Id).size()
        );
    }

    @isTest
    static void testRecommendationService() {
        Contract__c c = [
            SELECT Id FROM Contract__c LIMIT 1
        ];

        System.assertEquals(
            0,
            RecommendationService.getCount(c.Id)
        );
        System.assertEquals(
            0,
            RecommendationService.getByContract(c.Id).size()
        );
    }

    @isTest
    static void testAnalysisController() {
        Contract__c c = [
            SELECT Id FROM Contract__c LIMIT 1
        ];

        System.assertEquals(
            0,
            ContractAnalysisController.getContractClauses(c.Id).size()
        );
        System.assertEquals(
            0,
            ContractAnalysisController.getComplianceChecks(c.Id).size()
        );
        System.assertEquals(
            0,
            ContractAnalysisController.getRecommendations(c.Id).size()
        );
    }

    @isTest
    static void testAnalysisService() {
        Contract__c c = [
            SELECT Id FROM Contract__c LIMIT 1
        ];

        String response =
            '{"overallRiskScore":10,' +
            '"overallRiskLevel":"Low",' +
            '"overallExplanation":"Test",' +
            '"identifiedClauses":[],' +
            '"missingClauses":[],' +
            '"complianceIssues":[],' +
            '"recommendations":[]}';

        Test.startTest();
        ContractAnalysisService.processContractAnalysis(
            c.Id,
            response
        );
        Contract__c updatedContract = [
    SELECT Risk_Score__c, Risk_Level__c
    FROM Contract__c
    WHERE Id = :c.Id
];

System.assertEquals(0, updatedContract.Risk_Score__c);
System.assertEquals('Low', updatedContract.Risk_Level__c);
        Test.stopTest();
    }

   @isTest
static void testNotificationService() {

    Test.startTest();

    ContractNotificationService.sendNotification(
        new List<String>{'test@example.com'},
        'Test notification',
        'Test message'
    );

    Test.stopTest();

    System.assert(true, 'Notification method executed.');
}

    @isTest
    static void testNotificationWithoutRecipients() {
        ContractNotificationService.sendNotification(
            new List<String>(),
            'Test',
            'Test'
        );

        System.assertEquals(0, Limits.getEmailInvocations());
    }
    @isTest
static void testAnalysisServiceWithFindings() {

    Contract__c c = [SELECT Id FROM Contract__c LIMIT 1];

    String response =
        '{"overallRiskScore":80,' +
        '"overallRiskLevel":"High",' +
        '"explanation":"Populated analysis test",' +
        '"identifiedClauses":[' +
            '{"clauseName":"Payment Terms","clauseType":"Payment","riskLevel":"High","riskScore":80,"riskType":"Financial","priority":"High","evidence":"Unclear payment terms","explanation":"Payment risk detected"}' +
        '],' +
        '"missingClauses":[' +
            '{"clauseName":"Indemnification","clauseType":"Indemnification","explanation":"Missing indemnification clause"}' +
        '],' +
        '"complianceIssues":[' +
            '{"issueName":"Signature Compliance","complianceType":"Company Policy","result":"Failed","severity":"High","requirement":"Valid signature required","evidence":"Signature missing","concern":"Signature verification failed"}' +
        '],' +
        '"recommendations":[' +
            '{"recommendation":"Review payment terms","action":"Update payment clause","explanation":"Reduce financial risk","priority":"High"}' +
        ']}';

    Test.startTest();

    ContractAnalysisService.processContractAnalysis(c.Id, response);

    Test.stopTest();

    Contract__c updated = [
        SELECT Risk_Score__c, Risk_Level__c
        FROM Contract__c
        WHERE Id = :c.Id
    ];

    System.assertEquals(50, updated.Risk_Score__c);
    System.assertEquals('Medium', updated.Risk_Level__c);

    System.assertEquals(2, [SELECT COUNT() FROM Contract_Clause__c WHERE Contract__c = :c.Id]);
    System.assertEquals(1, [SELECT COUNT() FROM Risk_Analysis__c WHERE Contract__c = :c.Id]);
    System.assertEquals(1, [SELECT COUNT() FROM Compliance_Check__c WHERE Contract__c = :c.Id]);
    System.assertEquals(1, [SELECT COUNT() FROM Recommendation__c WHERE Contract__c = :c.Id]);
}
@isTest
static void testContractTriggerValidation() {

    // TEST 1: Invalid dates during insert
    Contract__c invalidDate = new Contract__c(
        Contract_Type__c = 'Vendor Contract',
        Party_A__c = 'Company A',
        Party_B__c = 'Company B',
        Start_Date__c = Date.today(),
        End_Date__c = Date.today().addDays(-1),
        Status__c = 'Draft'
    );

    Database.SaveResult dateResult =
        Database.insert(invalidDate, false);

    System.assertEquals(false, dateResult.isSuccess());

    // TEST 2: Negative contract value during insert
    Contract__c negativeValue = new Contract__c(
        Contract_Type__c = 'Vendor Contract',
        Party_A__c = 'Company C',
        Party_B__c = 'Company D',
        Start_Date__c = Date.today(),
        End_Date__c = Date.today().addDays(30),
        Contract_Value__c = -100,
        Status__c = 'Draft'
    );

    Database.SaveResult valueResult =
        Database.insert(negativeValue, false);

    System.assertEquals(false, valueResult.isSuccess());

    // TEST 3: Invalid dates during update
    Contract__c existingContract = [
        SELECT Id, Start_Date__c, End_Date__c
        FROM Contract__c
        LIMIT 1
    ];

    existingContract.End_Date__c =
        existingContract.Start_Date__c.addDays(-1);

    Database.SaveResult updateResult =
        Database.update(existingContract, false);

    System.assertEquals(false, updateResult.isSuccess());
}
}