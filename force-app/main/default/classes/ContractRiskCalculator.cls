public class ContractRiskCalculator {

    public class RiskInput {
        public Integer criticalRiskCount;
        public Integer highRiskCount;
        public Integer missingRequiredClauses;
        public Integer complianceFailures;
        public Integer missingOrPartialSignatures;
        public Integer unusualConditions;
    }

    public class RiskResult {
        public Integer riskScore;
        public String riskLevel;
    }

    public static List<RiskResult> calculate(List<RiskInput> inputs) {

        List<RiskResult> results = new List<RiskResult>();

        if (inputs == null) {
            return results;
        }

        for (RiskInput item : inputs) {

            Integer score = 0;

            if (item != null) {

                score += safeCount(item.criticalRiskCount) * 30;
                score += safeCount(item.highRiskCount) * 20;
                score += safeCount(item.missingRequiredClauses) * 15;
                score += safeCount(item.complianceFailures) * 15;
                score += safeCount(item.missingOrPartialSignatures) * 10;
                score += safeCount(item.unusualConditions) * 10;
            }

            if (score > 100) {
                score = 100;
            }

            RiskResult result = new RiskResult();
            result.riskScore = score;

            if (score >= 80) {
                result.riskLevel = 'Critical';
            } else if (score >= 60) {
                result.riskLevel = 'High';
            } else if (score >= 30) {
                result.riskLevel = 'Medium';
            } else {
                result.riskLevel = 'Low';
            }

            results.add(result);
        }

        return results;
    }

    private static Integer safeCount(Integer value) {
        if (value == null || value < 0) {
            return 0;
        }
        return value;
    }
}