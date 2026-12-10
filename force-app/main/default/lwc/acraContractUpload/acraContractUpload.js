import { LightningElement, api } from 'lwc';
import { updateRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { RefreshEvent } from 'lightning/refresh';

import ID_FIELD from '@salesforce/schema/Contract__c.Id';
import ANALYSIS_FIELD from '@salesforce/schema/Contract__c.Start_AI_Analysis__c';

export default class AcraContractUpload extends LightningElement {

    @api recordId;

    fileName;
    documentId;
    isLoading = false;

    acceptedFormats = ['.pdf', '.doc', '.docx'];

    get disableAnalyze() {
        return !this.documentId || this.isLoading;
    }

    handleUploadFinished(event) {
        const uploadedFiles = event.detail.files;

        if (uploadedFiles.length > 0) {
            this.fileName = uploadedFiles[0].name;
            this.documentId = uploadedFiles[0].documentId;

            this.showToast(
                'Upload Successful',
                this.fileName + ' uploaded successfully.',
                'success'
            );
        }
    }

    async handleAnalyze() {
        this.isLoading = true;

        try {
            // Reset checkbox to allow another analysis request
            await updateRecord({
                fields: {
                    [ID_FIELD.fieldApiName]: this.recordId,
                    [ANALYSIS_FIELD.fieldApiName]: false
                }
            });

            // Trigger existing record-triggered Flow
            await updateRecord({
                fields: {
                    [ID_FIELD.fieldApiName]: this.recordId,
                    [ANALYSIS_FIELD.fieldApiName]: true
                }
            });

            this.showToast(
                'Analysis Started',
                'ACRA Contract Intake Flow has been triggered.',
                'success'
            );

            this.dispatchEvent(new RefreshEvent());

        } catch (error) {
    console.error('ACRA UPDATE ERROR:', error);
    console.error('ERROR BODY:', JSON.stringify(error.body));

    let message = 'Unknown Salesforce error';

    if (error.body?.message) {
        message = error.body.message;
    } else if (error.body?.output?.errors?.length) {
        message = error.body.output.errors
            .map(item => item.message)
            .join('; ');
    } else if (error.body?.output?.fieldErrors) {
        message = JSON.stringify(error.body.output.fieldErrors);
    }

    this.showToast('Analysis Failed', message, 'error');

        } finally {
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}