public class ACRAFlowRiskScoring {

    public class Request {

        @InvocableVariable(required=true)
        public Id contractId;

        @InvocableVariable
        public String identifiedClausesJson;

        @InvocableVariable
        public String missingClausesJson;

        @InvocableVariable
        public String complianceIssuesJson;
    }

    @InvocableMethod(label='Calculate ACRA Weighted Risk Score')
    public static void calculateRisk(List<Request> requests) {

        List<Contract__c> contractsToUpdate =
            new List<Contract__c>();

        List<ContractRiskCalculator.RiskInput> inputs =
            new List<ContractRiskCalculator.RiskInput>();

        List<Id> contractIds = new List<Id>();

        for (Request req : requests) {

            if (req.contractId == null) {
                continue;
            }

            ContractRiskCalculator.RiskInput input =
                new ContractRiskCalculator.RiskInput();

            List<Object> identified =
                parseArray(req.identifiedClausesJson);

            List<Object> missing =
                parseArray(req.missingClausesJson);

            List<Object> compliance =
                parseArray(req.complianceIssuesJson);

            // Count Critical and High identified risks
            for (Object obj : identified) {

                Map<String, Object> item =
                    (Map<String, Object>) obj;

                String level = getText(item, 'riskLevel');

                if (level == null) {
                    continue;
                }

                if (level.equalsIgnoreCase('Critical')) {
                    input.criticalRiskCount =
                        safeCount(input.criticalRiskCount) + 1;
                }
                else if (level.equalsIgnoreCase('High')) {
                    input.highRiskCount =
                        safeCount(input.highRiskCount) + 1;
                }
            }

            // Count missing clauses
            input.missingRequiredClauses = missing.size();

            // Count failed compliance checks
            for (Object obj : compliance) {

                Map<String, Object> item =
                    (Map<String, Object>) obj;

                String result = getText(item, 'result');

                if (
                    result != null &&
                    result.equalsIgnoreCase('Failed')
                ) {
                    input.complianceFailures =
                        safeCount(input.complianceFailures) + 1;
                }
            }

            inputs.add(input);
            contractIds.add(req.contractId);
        }

        List<ContractRiskCalculator.RiskResult> results =
            ContractRiskCalculator.calculate(inputs);

        for (Integer i = 0; i < results.size(); i++) {

            ContractRiskCalculator.RiskResult result =
                results[i];

            contractsToUpdate.add(
                new Contract__c(
                    Id = contractIds[i],
                    Risk_Score__c = result.riskScore,
                    Risk_Level__c = result.riskLevel
                )
            );
        }

        if (!contractsToUpdate.isEmpty()) {
            update contractsToUpdate;
        }
    }

    private static List<Object> parseArray(String jsonText) {

        if (
            String.isBlank(jsonText) ||
            jsonText == 'null'
        ) {
            return new List<Object>();
        }

        return (List<Object>) JSON.deserializeUntyped(jsonText);
    }

    private static String getText(
        Map<String, Object> item,
        String fieldName
    ) {
        Object value = item.get(fieldName);

        return value == null
            ? null
            : String.valueOf(value);
    }

    private static Integer safeCount(Integer value) {
        return value == null ? 0 : value;
    }
}