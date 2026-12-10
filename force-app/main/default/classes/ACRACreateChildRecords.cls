public class ACRACreateChildRecords {

    public class Request {
        @InvocableVariable(required=true)
        public Id contractId;

        @InvocableVariable
        public String identifiedClausesJson;

        @InvocableVariable
        public String missingClausesJson;

        @InvocableVariable
        public String complianceIssuesJson;

        @InvocableVariable
        public String recommendationsJson;
    }

    @InvocableMethod(label='Create ACRA Child Records')
    public static void createRecords(List<Request> requests) {

        List<Contract_Clause__c> clauses =
            new List<Contract_Clause__c>();

        List<Risk_Analysis__c> risks =
            new List<Risk_Analysis__c>();

        List<Compliance_Check__c> checks =
            new List<Compliance_Check__c>();

        List<Recommendation__c> recommendations =
            new List<Recommendation__c>();

        Map<String, Contract_Clause__c> clauseMap =
            new Map<String, Contract_Clause__c>();

        Map<String, Risk_Analysis__c> riskMap =
            new Map<String, Risk_Analysis__c>();

        for (Request req : requests) {

            if (req.contractId == null) {
                continue;
            }

            List<Object> identified =
                parseArray(req.identifiedClausesJson);

            List<Object> missing =
                parseArray(req.missingClausesJson);

            List<Object> compliance =
                parseArray(req.complianceIssuesJson);

            List<Object> recs =
                parseArray(req.recommendationsJson);

            for (Object obj : identified) {

                Map<String, Object> item =
                    (Map<String, Object>) obj;

                String name = getText(item, 'clauseName');

                if (String.isBlank(name)) continue;

                String key = makeKey(
                    req.contractId, 'IDENTIFIED', name
                );

                Contract_Clause__c clause =
                    new Contract_Clause__c();

                clause.Name = name;
                clause.Contract__c = req.contractId;
                clause.AI_Source_Key__c = key;
                clause.Clause_Type__c =
                    validClauseType(getText(item, 'clauseType'));
                clause.Clause_Text__c =
                    getText(item, 'evidence');
                clause.Risk_Level__c =
                    validRiskLevel(getText(item, 'riskLevel'));
                clause.Risk_Score__c =
                    getNumber(item, 'riskScore');
                clause.AI_Explaination__c =
                    getText(item, 'explanation');

                clauseMap.put(key, clause);

                Risk_Analysis__c risk =
                    new Risk_Analysis__c();

                risk.Name = name;
                risk.Contract__c = req.contractId;
                risk.AI_Source_Key__c = key;
                risk.Risk_Description__c =
                    getText(item, 'explanation');
                risk.AI_Explaination__c =
                    getText(item, 'explanation');
                risk.Evidence__c =
                    getText(item, 'evidence');
                risk.Risk_Level__c =
                    validRiskLevel(getText(item, 'riskLevel'));
                risk.Risk_Score__c =
                    getNumber(item, 'riskScore');
                risk.Risk_Type__c =
                    validRiskType(getText(item, 'riskType'));
                risk.Priority__c =
                    validPriority(getText(item, 'priority'));
                risk.Status__c = 'Open';
                risk.Detected_Date__c = System.now();

                riskMap.put(key, risk);
            }

            for (Object obj : missing) {

                Map<String, Object> item =
                    (Map<String, Object>) obj;

                String name = getText(item, 'clauseName');

                if (String.isBlank(name)) continue;

                String key = makeKey(
                    req.contractId, 'MISSING', name
                );

                Contract_Clause__c clause =
                    new Contract_Clause__c();

                clause.Name = name;
                clause.Contract__c = req.contractId;
                clause.AI_Source_Key__c = key;
                clause.Clause_Type__c =
                    validClauseType(getText(item, 'clauseType'));
                clause.Missing_Clause__c = true;
                clause.AI_Explaination__c =
                    getText(item, 'explanation');

                clauseMap.put(key, clause);
            }

            for (Object obj : compliance) {

                Map<String, Object> item =
                    (Map<String, Object>) obj;

                String name = getText(item, 'issueName');

                if (String.isBlank(name)) continue;

                Compliance_Check__c check =
                    new Compliance_Check__c();

                check.Name = name;
                check.Contract__c = req.contractId;
                check.AI_Source_Key__c =
                    makeKey(req.contractId, 'COMPLIANCE', name);
                check.Compliance_Type__c =
                    validComplianceType(
                        getText(item, 'complianceType')
                    );
                check.Requirement__c =
                    getText(item, 'requirement');
                check.Result__c =
                    validResult(getText(item, 'result'));
                check.Severity__c =
                    validSeverity(getText(item, 'severity'));
                check.Evidence__c =
                    getText(item, 'evidence');
                check.AI_Findings__c =
                    getText(item, 'concern');
                check.Checked_Date__c = System.now();

                checks.add(check);
            }

            for (Object obj : recs) {

                Map<String, Object> item =
                    (Map<String, Object>) obj;

                String recommendationText =
                    getText(item, 'recommendation');

                if (String.isBlank(recommendationText)) continue;

                Recommendation__c rec =
                    new Recommendation__c();

                rec.Name = recommendationText.length() > 80
                    ? recommendationText.substring(0, 80)
                    : recommendationText;

                rec.Contract__c = req.contractId;
                rec.AI_Source_Key__c =
                    makeKey(
                        req.contractId,
                        'RECOMMENDATION',
                        recommendationText
                    );

                rec.Recommendation__c =
                    recommendationText +
                    '\n\nAction: ' +
                    getText(item, 'action');

                rec.Reason__c =
                    getText(item, 'explanation');

                rec.Priority__c =
                    validPriority(getText(item, 'priority'));

                rec.Status__c = 'New';
                rec.AI_Generated__c = true;

                recommendations.add(rec);
            }
        }

        clauses.addAll(clauseMap.values());
        risks.addAll(riskMap.values());

        if (!clauses.isEmpty()) {
            Database.upsert(
                clauses,
                Contract_Clause__c.AI_Source_Key__c,
                true
            );
        }

        if (!risks.isEmpty()) {

            Set<String> clauseKeys = new Set<String>();

            for (Risk_Analysis__c risk : risks) {
                clauseKeys.add(risk.AI_Source_Key__c);
            }

            Map<String, Id> clauseIds =
                new Map<String, Id>();

            for (Contract_Clause__c clause : [
                SELECT Id, AI_Source_Key__c
                FROM Contract_Clause__c
                WHERE AI_Source_Key__c IN :clauseKeys
            ]) {
                clauseIds.put(clause.AI_Source_Key__c, clause.Id);
            }

            for (Risk_Analysis__c risk : risks) {
                risk.Clause__c =
                    clauseIds.get(risk.AI_Source_Key__c);
            }

            Database.upsert(
                risks,
                Risk_Analysis__c.AI_Source_Key__c,
                true
            );
        }

        if (!checks.isEmpty()) {
            Database.upsert(
                checks,
                Compliance_Check__c.AI_Source_Key__c,
                true
            );
        }

        if (!recommendations.isEmpty()) {
            Database.upsert(
                recommendations,
                Recommendation__c.AI_Source_Key__c,
                true
            );
        }
    }

    private static List<Object> parseArray(String jsonText) {

        if (String.isBlank(jsonText) ||
            jsonText == 'null') {
            return new List<Object>();
        }

        return (List<Object>) JSON.deserializeUntyped(jsonText);
    }

    private static String getText(
        Map<String, Object> item,
        String fieldName
    ) {
        Object value = item.get(fieldName);
        return value == null ? null : String.valueOf(value);
    }

    private static Decimal getNumber(
        Map<String, Object> item,
        String fieldName
    ) {
        Object value = item.get(fieldName);

        return value == null
            ? null
            : Decimal.valueOf(String.valueOf(value));
    }

    private static String makeKey(
        Id contractId,
        String category,
        String name
    ) {
        String source =
            String.valueOf(contractId) +
            '|' + category +
            '|' + name.trim().toLowerCase();

        return EncodingUtil.convertToHex(
            Crypto.generateDigest('SHA-256', Blob.valueOf(source))
        );
    }

    private static String validClauseType(String value) {
        Set<String> allowed = new Set<String>{
            'Payment', 'Termination', 'Renewal', 'Liability',
            'Indemnification', 'Confidentiality',
            'Intellectual Property', 'Data Privacy',
            'Governing Law', 'Dispute Resolution',
            'Delivery/SLA', 'Penalty/Damages', 'Audit',
            'Insurance', 'Non-Compete / Restriction', 'Other'
        };

        return allowed.contains(value) ? value : 'Other';
    }

    private static String validRiskLevel(String value) {
        Set<String> allowed = new Set<String>{
            'Low', 'Medium', 'High', 'Critical'
        };
        return allowed.contains(value) ? value : 'Medium';
    }

    private static String validRiskType(String value) {
        Set<String> allowed = new Set<String>{
            'Legal', 'Financial', 'Compliance', 'Operational'
        };
        return allowed.contains(value) ? value : 'Legal';
    }

    private static String validPriority(String value) {
        Set<String> allowed = new Set<String>{
            'Low', 'Medium', 'High', 'Critical'
        };
        return allowed.contains(value) ? value : 'Medium';
    }

    private static String validComplianceType(String value) {
        Set<String> allowed = new Set<String>{
            'Company Policy', 'Privacy', 'NDA', 'Other'
        };
        return allowed.contains(value) ? value : 'Other';
    }

    private static String validResult(String value) {
        Set<String> allowed = new Set<String>{
            'Passed', 'Failed', 'Review Required'
        };
        return allowed.contains(value) ? value : 'Review Required';
    }

    private static String validSeverity(String value) {
        Set<String> allowed = new Set<String>{
            'Low', 'Medium', 'High'
        };
        return allowed.contains(value) ? value : 'Medium';
    }
}