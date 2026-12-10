public class ContractTriggerHandler {

    public static void beforeInsert(List<Contract__c> contracts) {
        validateContracts(contracts);
    }

    public static void beforeUpdate(List<Contract__c> contracts) {
        validateContracts(contracts);
    }

    private static void validateContracts(List<Contract__c> contracts) {

        for (Contract__c contractRecord : contracts) {

            if (
                contractRecord.Start_Date__c != null &&
                contractRecord.End_Date__c != null &&
                contractRecord.End_Date__c < contractRecord.Start_Date__c
            ) {
                contractRecord.addError(
                    'End Date must be after Start Date.'
                );
            }

            if (
                contractRecord.Contract_Value__c != null &&
                contractRecord.Contract_Value__c < 0
            ) {
                contractRecord.addError(
                    'Contract Value cannot be negative.'
                );
            }
        }
    }
}