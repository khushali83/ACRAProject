import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import { LightningElement, api, wire } from 'lwc';

import getContractClauses
    from '@salesforce/apex/ContractAnalysisController.getContractClauses';

import getComplianceChecks
    from '@salesforce/apex/ContractAnalysisController.getComplianceChecks';

import getRecommendations
    from '@salesforce/apex/ContractAnalysisController.getRecommendations';

export default class AcraContractDashboard extends LightningElement {

    @api recordId;

    clauses = [];
    complianceChecks = [];
    recommendations = [];

    clauseError;
    complianceError;
    recommendationError;

    clauseColumns = [
        { label: 'Clause Type', fieldName: 'Clause_Type__c' },
        { label: 'Risk Level', fieldName: 'Risk_Level__c' },
        { label: 'Risk Score', fieldName: 'Risk_Score__c', type: 'number' },
        { label: 'Missing Clause', fieldName: 'Missing_Clause__c', type: 'boolean' },
        { label: 'Human Review Required', fieldName: 'Human_Review_Required__c', type: 'boolean' },
        { label: 'Reviewer Decision', fieldName: 'Reviewer_Decision__c' }
    ];

    complianceColumns = [
        { label: 'Compliance Type', fieldName: 'Compliance_Type__c' },
        { label: 'Requirement', fieldName: 'Requirement__c' },
        { label: 'Result', fieldName: 'Result__c' },
        { label: 'Severity', fieldName: 'Severity__c' },
        { label: 'Checked Date', fieldName: 'Checked_Date__c', type: 'date' }
    ];

    recommendationColumns = [
        { label: 'Recommendation', fieldName: 'Recommendation__c' },
        { label: 'Priority', fieldName: 'Priority__c' },
        { label: 'Status', fieldName: 'Status__c' },
        { label: 'Due Date', fieldName: 'Due_Date__c', type: 'date' },
        { label: 'AI Generated', fieldName: 'AI_Generated__c', type: 'boolean' }
    ];

    @wire(getContractClauses, { contractId: '$recordId' })
    wiredClauses({ data, error }) {
        if (data) {
            this.clauses = data;
            this.clauseError = undefined;
        } else if (error) {
            this.clauseError = error;
            this.clauses = [];
        }
    }

    @wire(getComplianceChecks, { contractId: '$recordId' })
    wiredCompliance({ data, error }) {
        if (data) {
            this.complianceChecks = data;
            this.complianceError = undefined;
        } else if (error) {
            this.complianceError = error;
            this.complianceChecks = [];
        }
    }

    @wire(getRecommendations, { contractId: '$recordId' })
    wiredRecommendations({ data, error }) {
        if (data) {
            this.recommendations = data;
            this.recommendationError = undefined;
        } else if (error) {
            this.recommendationError = error;
            this.recommendations = [];
        }
    }

    get clauseCount() {
        return this.clauses.length;
    }

    get complianceCount() {
        return this.complianceChecks.length;
    }

    get recommendationCount() {
        return this.recommendations.length;
    }

    // Risk counts

    get criticalCount() {
        return this.clauses.filter(
            item => item.Risk_Level__c === 'Critical'
        ).length;
    }

    get highCount() {
        return this.clauses.filter(
            item => item.Risk_Level__c === 'High'
        ).length;
    }

    get mediumCount() {
        return this.clauses.filter(
            item => item.Risk_Level__c === 'Medium'
        ).length;
    }

    get lowCount() {
        return this.clauses.filter(
            item => item.Risk_Level__c === 'Low'
        ).length;
    }

    get hasClauses() {
        return this.clauses.length > 0;
    }

    get hasComplianceChecks() {
        return this.complianceChecks.length > 0;
    }

    get hasRecommendations() {
        return this.recommendations.length > 0;
    }
       handleViewRisks() {
    const section = this.template.querySelector('.risk-summary');

    if (section) {
        section.scrollIntoView({
            behavior: 'smooth',
            block: 'center'
        });
    }
}

handleViewClauses() {
    const section = this.template.querySelector('.clause-section');

    if (section) {
        section.scrollIntoView({
            behavior: 'smooth',
            block: 'center'
        });
    }
}
    handleAskAI() {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'AI Assistant',
                message: 'Agentforce integration will be connected in the next stage.',
                variant: 'info'
            })
        );
    }
}