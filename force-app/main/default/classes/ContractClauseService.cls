public with sharing class ContractClauseService {

    public static List<Contract_Clause__c> getClausesByContract(Id contractId) {
        if (contractId == null) {
            return new List<Contract_Clause__c>();
        }

        return [
            SELECT Id, Contract__c, Clause_Type__c, Clause_Text__c,
                   Risk_Level__c, Risk_Score__c, Missing_Clause__c,
                   AI_Confidence__c, Human_Review_Required__c,
                   Recommendation_Text__c, Reviewer_Decision__c
            FROM Contract_Clause__c
            WHERE Contract__c = :contractId
            ORDER BY CreatedDate DESC
        ];
    }

    public static Integer getClauseCount(Id contractId) {
        if (contractId == null) return 0;

        return [
            SELECT COUNT()
            FROM Contract_Clause__c
            WHERE Contract__c = :contractId
        ];
    }
}