@isTest
private class ContractRiskCalculatorTest {

    @isTest
    static void testRiskScenarios() {

        List<ContractRiskCalculator.RiskInput> inputs =
            new List<ContractRiskCalculator.RiskInput>();

        // No risks
        ContractRiskCalculator.RiskInput low =
            new ContractRiskCalculator.RiskInput();

        // Critical risk
        ContractRiskCalculator.RiskInput critical =
            new ContractRiskCalculator.RiskInput();
        critical.criticalRiskCount = 3;

        // Multiple risks
        ContractRiskCalculator.RiskInput multiple =
            new ContractRiskCalculator.RiskInput();
        multiple.highRiskCount = 2;
        multiple.missingRequiredClauses = 1;

        // Score exceeds 100
        ContractRiskCalculator.RiskInput capped =
            new ContractRiskCalculator.RiskInput();
        capped.criticalRiskCount = 5;

        inputs.add(low);
        inputs.add(critical);
        inputs.add(multiple);
        inputs.add(capped);

        Test.startTest();
        List<ContractRiskCalculator.RiskResult> results =
            ContractRiskCalculator.calculate(inputs);
        Test.stopTest();

        System.assertEquals(4, results.size());

        System.assertEquals(0, results[0].riskScore);
        System.assertEquals('Low', results[0].riskLevel);

        System.assertEquals(90, results[1].riskScore);
        System.assertEquals('Critical', results[1].riskLevel);

        System.assertEquals(55, results[2].riskScore);
        System.assertEquals('Medium', results[2].riskLevel);

        System.assertEquals(100, results[3].riskScore);
        System.assertEquals('Critical', results[3].riskLevel);
    }

    @isTest
    static void testNullAndEmptyInputs() {

        System.assertEquals(
            0,
            ContractRiskCalculator.calculate(null).size()
        );

        System.assertEquals(
            0,
            ContractRiskCalculator.calculate(
                new List<ContractRiskCalculator.RiskInput>()
            ).size()
        );
    }
}