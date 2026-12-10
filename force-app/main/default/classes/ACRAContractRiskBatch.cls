global class ACRAContractRiskBatch
    implements Database.Batchable<SObject> {

    global Database.QueryLocator start(
        Database.BatchableContext context
    ) {
        return Database.getQueryLocator(
            'SELECT Id FROM Contract__c'
        );
    }

    global void execute(
        Database.BatchableContext context,
        List<Contract__c> scope
    ) {

        Set<Id> contractIds = new Set<Id>();

        for (Contract__c c : scope) {
            contractIds.add(c.Id);
        }

        Map<Id, ContractRiskCalculator.RiskInput> inputs =
            new Map<Id, ContractRiskCalculator.RiskInput>();

        for (Id contractId : contractIds) {
            inputs.put(
                contractId,
                new ContractRiskCalculator.RiskInput()
            );
        }

        for (Contract_Clause__c clause : [
            SELECT Contract__c, Risk_Level__c, Missing_Clause__c
            FROM Contract_Clause__c
            WHERE Contract__c IN :contractIds
        ]) {

            ContractRiskCalculator.RiskInput input =
                inputs.get(clause.Contract__c);

            if (input == null) continue;

            if (clause.Missing_Clause__c == true) {
                input.missingRequiredClauses =
                    (input.missingRequiredClauses == null
                    ? 0 : input.missingRequiredClauses) + 1;
            }
            else if (clause.Risk_Level__c == 'Critical') {
                input.criticalRiskCount =
                    (input.criticalRiskCount == null
                    ? 0 : input.criticalRiskCount) + 1;
            }
            else if (clause.Risk_Level__c == 'High') {
                input.highRiskCount =
                    (input.highRiskCount == null
                    ? 0 : input.highRiskCount) + 1;
            }
        }

        for (Compliance_Check__c checkRecord : [
            SELECT Contract__c, Result__c
            FROM Compliance_Check__c
            WHERE Contract__c IN :contractIds
            AND Result__c = 'Failed'
        ]) {

            ContractRiskCalculator.RiskInput input =
                inputs.get(checkRecord.Contract__c);

            if (input != null) {
                input.complianceFailures =
                    (input.complianceFailures == null
                    ? 0 : input.complianceFailures) + 1;
            }
        }

        List<Contract__c> updates = new List<Contract__c>();

        for (Id contractId : inputs.keySet()) {

            ContractRiskCalculator.RiskInput input =
                inputs.get(contractId);

            ContractRiskCalculator.RiskResult result =
                ContractRiskCalculator.calculate(
                    new List<ContractRiskCalculator.RiskInput>{
                        input
                    }
                )[0];

            updates.add(new Contract__c(
                Id = contractId,
                Risk_Score__c = result.riskScore,
                Risk_Level__c = result.riskLevel
            ));
        }

       if (!updates.isEmpty()) {
    Database.SaveResult[] results = Database.update(updates, false);

    for (Integer i = 0; i < results.size(); i++) {
        if (!results[i].isSuccess()) {
            for (Database.Error err : results[i].getErrors()) {
                System.debug(
                    'ACRA BATCH UPDATE ERROR: ' + err.getMessage()
                );
            }
        }
    }
}
    }

    global void finish(Database.BatchableContext context) {
        System.debug('ACRA Risk Batch Completed.');
    }
}