public class ContractAnalysisService {

    public static void processContractAnalysis(
        Id contractId,
        String jsonResponse
    ) {
        if (contractId == null) {
            throw new IllegalArgumentException(
                'Contract Id is required.'
            );
        }

        if (String.isBlank(jsonResponse)) {
            throw new IllegalArgumentException(
                'AI analysis response is required.'
            );
        }

        List<ACRAJsonParserResponse> parsedResults =
            ACRAJsonParser.parseResponse(
                new List<String>{jsonResponse}
            );

        if (parsedResults == null || parsedResults.isEmpty()) {
            throw new IllegalArgumentException(
                'Unable to parse AI response.'
            );
        }

        ACRAJsonParserResponse parsed = parsedResults[0];

        // Create child records
        ACRACreateChildRecords.Request request =
            new ACRACreateChildRecords.Request();

        request.contractId = String.valueOf(contractId);
        request.identifiedClausesJson = parsed.identifiedClausesJson;
        request.missingClausesJson = parsed.missingClausesJson;
        request.complianceIssuesJson = parsed.complianceIssuesJson;
        request.recommendationsJson = parsed.recommendationsJson;

        ACRACreateChildRecords.createRecords(
            new List<ACRACreateChildRecords.Request>{request}
        );

        // Calculate weighted risk score
        ContractRiskCalculator.RiskInput input =
            new ContractRiskCalculator.RiskInput();

        List<Object> clauses = parseArray(
            parsed.identifiedClausesJson
        );

        List<Object> missingClauses = parseArray(
            parsed.missingClausesJson
        );

        List<Object> complianceIssues = parseArray(
            parsed.complianceIssuesJson
        );

        for (Object item : clauses) {
            if (!(item instanceof Map<String, Object>)) {
                continue;
            }

            Map<String, Object> finding =
                (Map<String, Object>) item;

            String level = getValue(
                finding,
                new List<String>{'riskLevel', 'risk_level'}
            );

            if (level != null && level.equalsIgnoreCase('Critical')) {
                input.criticalRiskCount =
                    valueOrZero(input.criticalRiskCount) + 1;

            } else if (
                level != null && level.equalsIgnoreCase('High')
            ) {
                input.highRiskCount =
                    valueOrZero(input.highRiskCount) + 1;
            }

            String type = getValue(
                finding,
                new List<String>{
                    'category', 'type', 'clause_type', 'concern'
                }
            );

            if (
                type != null &&
                (
                    type.toLowerCase().contains('unusual') ||
                    type.toLowerCase().contains('non-standard')
                )
            ) {
                input.unusualConditions =
                    valueOrZero(input.unusualConditions) + 1;
            }
        }

        input.missingRequiredClauses = missingClauses.size();

        for (Object item : complianceIssues) {
            if (!(item instanceof Map<String, Object>)) {
                continue;
            }

            Map<String, Object> issue =
                (Map<String, Object>) item;

            String status = getValue(
                issue,
                new List<String>{'status', 'result', 'outcome'}
            );

            String category = getValue(
                issue,
                new List<String>{'category', 'type', 'name', 'concern'}
            );

            if (
                status != null &&
                (
                    status.toLowerCase().contains('failed') ||
                    status.toLowerCase().contains('non-compliant')
                )
            ) {
                input.complianceFailures =
                    valueOrZero(input.complianceFailures) + 1;
            }

            if (
                category != null &&
                category.toLowerCase().contains('signature') &&
                status != null &&
                (
                    status.toLowerCase().contains('missing') ||
                    status.toLowerCase().contains('partial')
                )
            ) {
                input.missingOrPartialSignatures =
                    valueOrZero(input.missingOrPartialSignatures) + 1;
            }
        }

        List<ContractRiskCalculator.RiskResult> results =
            ContractRiskCalculator.calculate(
                new List<ContractRiskCalculator.RiskInput>{input}
            );

        ContractRiskCalculator.RiskResult calculated = results[0];

        // Save calculated score and level on Contract
        update new Contract__c(
            Id = contractId,
            Risk_Score__c = calculated.riskScore,
            Risk_Level__c = calculated.riskLevel
        );
    }

    private static List<Object> parseArray(String jsonText) {
        if (String.isBlank(jsonText)) {
            return new List<Object>();
        }

        Object parsed = JSON.deserializeUntyped(jsonText);

        if (parsed instanceof List<Object>) {
            return (List<Object>) parsed;
        }

        return new List<Object>();
    }

    private static String getValue(
        Map<String, Object> data,
        List<String> keys
    ) {
        for (String key : keys) {
            if (data.containsKey(key) && data.get(key) != null) {
                return String.valueOf(data.get(key));
            }
        }

        return null;
    }

    private static Integer valueOrZero(Integer value) {
        return value == null ? 0 : value;
    }
}