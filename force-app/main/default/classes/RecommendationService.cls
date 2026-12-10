public with sharing class RecommendationService {

    public static List<Recommendation__c> getByContract(Id contractId) {
        if (contractId == null) {
            return new List<Recommendation__c>();
        }

        return [
            SELECT Id, Contract__c, Recommendation__c, Reason__c,
                   Risk__c, Priority__c, Status__c, Assigned_To__c,
                   Due_Date__c, Completed_Date__c, Reviewer_Notes__c,
                   AI_Generated__c
            FROM Recommendation__c
            WHERE Contract__c = :contractId
            ORDER BY CreatedDate DESC
        ];
    }
    public static Integer getCount(Id contractId) {
    if (contractId == null) return 0;

    return [
        SELECT COUNT()
        FROM Recommendation__c
        WHERE Contract__c = :contractId
    ];
}
}