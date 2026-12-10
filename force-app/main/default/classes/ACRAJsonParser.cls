public class ACRAJsonParser {

    @InvocableMethod(label='Parse ACRA JSON Response')
    public static List<ACRAJsonParserResponse> parseResponse(
        List<String> jsonResponses
    ) {
        List<ACRAJsonParserResponse> results =
            new List<ACRAJsonParserResponse>();

        for (String jsonText : jsonResponses) {

            ACRAJsonParserResponse output =
                new ACRAJsonParserResponse();

            if (String.isBlank(jsonText)) {
                results.add(output);
                continue;
            }

            Map<String, Object> data =
                (Map<String, Object>) JSON.deserializeUntyped(jsonText);

            output.overallRiskScore =
                convertToInteger(data.get('overallRiskScore'));

            output.overallRiskLevel =
                (String) data.get('overallRiskLevel');

            output.overallExplanation =
                (String) data.get('explanation');

            output.identifiedClausesJson =
                JSON.serialize(data.get('identifiedClauses'));

            output.missingClausesJson =
                JSON.serialize(data.get('missingClauses'));

            output.complianceIssuesJson =
                JSON.serialize(data.get('complianceIssues'));

            output.recommendationsJson =
                JSON.serialize(data.get('recommendations'));

            results.add(output);
        }

        return results;
    }

    private static Integer convertToInteger(Object value) {

        if (value == null) {
            return null;
        }

        return Decimal.valueOf(String.valueOf(value)).intValue();
    }
}