public with sharing class ContractAnalysisController {

    @AuraEnabled(cacheable=true)
    public static List<Contract_Clause__c> getContractClauses(
        Id contractId
    ) {
        return ContractClauseService.getClausesByContract(contractId);
    }

    @AuraEnabled(cacheable=true)
    public static List<Compliance_Check__c> getComplianceChecks(
        Id contractId
    ) {
        return ComplianceAnalysisService.getChecksByContract(contractId);
    }

    @AuraEnabled(cacheable=true)
    public static List<Recommendation__c> getRecommendations(
        Id contractId
    ) {
        return RecommendationService.getByContract(contractId);
    }
}