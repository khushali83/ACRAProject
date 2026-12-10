@IsTest
private class ACRAAsyncApexTest {

   @IsTest
static void testQueueableInvoker() {

    Contract__c contractRecord = new Contract__c(
        Contract_Type__c = 'Vendor Contract',
        Party_A__c = 'Company A',
        Party_B__c = 'Company B',
        Start_Date__c = Date.today(),
        End_Date__c = Date.today().addDays(365),
        Status__c = 'Draft'
    );

    insert contractRecord;

    String response =
        '{"overallRiskScore":10,' +
        '"overallRiskLevel":"Low",' +
        '"overallExplanation":"Queueable Test",' +
        '"identifiedClauses":[],' +
        '"missingClauses":[],' +
        '"complianceIssues":[],' +
        '"recommendations":[]}';

    ACRAQueueableInvoker.Request req =
        new ACRAQueueableInvoker.Request();

    req.contractId = contractRecord.Id;
    req.jsonResponse = response;

    Test.startTest();

    ACRAQueueableInvoker.enqueueAnalysis(
        new List<ACRAQueueableInvoker.Request>{req}
    );

    Test.stopTest();

    Contract__c updatedContract = [
        SELECT Id, Risk_Level__c
        FROM Contract__c
        WHERE Id = :contractRecord.Id
    ];

    System.assertEquals(
        'Low',
        updatedContract.Risk_Level__c
    );
}

   @IsTest
static void testBatchExecution() {

    Contract__c contractRecord = new Contract__c(
        Contract_Type__c = 'Vendor Contract',
        Party_A__c = 'Company A',
        Party_B__c = 'Company B',
        Start_Date__c = Date.today(),
        End_Date__c = Date.today().addDays(365),
        Status__c = 'Legal Review',
Reviewer__c = UserInfo.getUserId()
    );

    insert contractRecord;

    List<Contract_Clause__c> clauses =
        new List<Contract_Clause__c>{
            new Contract_Clause__c(
                Contract__c = contractRecord.Id,
                Clause_Type__c = 'Payment',
                Clause_Text__c = 'Payment terms',
                Risk_Level__c = 'Critical',
                Risk_Score__c = 90,
                Missing_Clause__c = false
            ),
            new Contract_Clause__c(
                Contract__c = contractRecord.Id,
                Clause_Type__c = 'Termination',
                Clause_Text__c = 'Termination terms',
                Risk_Level__c = 'High',
                Risk_Score__c = 75,
                Missing_Clause__c = false
            ),
            new Contract_Clause__c(
                Contract__c = contractRecord.Id,
                Clause_Type__c = 'Confidentiality',
                Clause_Text__c = 'Confidentiality terms',
                Risk_Level__c = 'Low',
                Risk_Score__c = 20,
                Missing_Clause__c = true
            )
        };

    insert clauses;

    Test.startTest();

    Database.executeBatch(
        new ACRAContractRiskBatch(),
        200
    );

    Test.stopTest();

    Contract__c updatedContract = [
        SELECT Id, Risk_Score__c, Risk_Level__c
        FROM Contract__c
        WHERE Id = :contractRecord.Id
    ];

    System.assertNotEquals(null, updatedContract.Risk_Score__c);
    System.assertNotEquals(null, updatedContract.Risk_Level__c);
}

    @IsTest
    static void testScheduler() {

        Test.startTest();

        String jobId = System.schedule(
            'ACRA Risk Scheduler Test',
            '0 0 0 15 12 ? 2099',
            new ACRAContractRiskScheduler()
        );

        Test.stopTest();

        System.assertNotEquals(null, jobId);
    }
        @IsTest
    static void testProcessAnalysisNullContractId() {

        Boolean exceptionThrown = false;

        try {
            ContractAnalysisService.processContractAnalysis(
                null,
                '{}'
            );
        } catch (IllegalArgumentException e) {
            exceptionThrown = true;
            System.assertEquals(
                'Contract Id is required.',
                e.getMessage()
            );
        }

        System.assert(
            exceptionThrown,
            'Expected exception for null Contract Id.'
        );
    }

    @IsTest
    static void testProcessAnalysisBlankResponse() {

        Contract__c contractRecord = new Contract__c(
            Contract_Type__c = 'Vendor Contract',
            Party_A__c = 'Company A',
            Party_B__c = 'Company B',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(365),
            Status__c = 'Draft'
        );

        insert contractRecord;

        Boolean exceptionThrown = false;

        try {
            ContractAnalysisService.processContractAnalysis(
                contractRecord.Id,
                ''
            );
        } catch (IllegalArgumentException e) {
            exceptionThrown = true;
            System.assertEquals(
                'AI analysis response is required.',
                e.getMessage()
            );
        }

        System.assert(
            exceptionThrown,
            'Expected exception for blank AI response.'
        );
    }
    @IsTest
static void testQueueableNullContractId() {

    Boolean exceptionThrown = false;

    Test.startTest();

    try {
        System.enqueueJob(
            new ACRAContractAnalysisQueueable(null, '{}')
        );
        Test.stopTest();

    } catch (Exception e) {
        exceptionThrown = true;
    }

    System.assert(
        exceptionThrown,
        'Expected exception for null Contract ID.'
    );
}


@IsTest
static void testQueueableBlankResponse() {

    Contract__c c = new Contract__c(
        Contract_Type__c = 'Vendor Contract',
        Party_A__c = 'Company A',
        Party_B__c = 'Company B',
        Start_Date__c = Date.today(),
        End_Date__c = Date.today().addDays(365),
        Status__c = 'Draft'
    );

    insert c;

    Boolean exceptionThrown = false;

    Test.startTest();

    try {
        System.enqueueJob(
            new ACRAContractAnalysisQueueable(c.Id, '')
        );
        Test.stopTest();

    } catch (Exception e) {
        exceptionThrown = true;
    }

    System.assert(
        exceptionThrown,
        'Expected exception for blank analysis response.'
    );
}
}