trigger ContractTrigger on Contract__c (before insert, before update) {

    if (Trigger.isBefore && Trigger.isInsert) {
        ContractTriggerHandler.beforeInsert(Trigger.new);
    }

    if (Trigger.isBefore && Trigger.isUpdate) {
        ContractTriggerHandler.beforeUpdate(Trigger.new);
    }
}