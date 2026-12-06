import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import getRecentDisruptions
    from '@salesforce/apex/TravelCareLWCController.getRecentDisruptions';

const COLUMNS = [
    { label: 'Disruption Number', fieldName: 'Name' },
    { label: 'Disruption Type', fieldName: 'Disruption_Type__c' },
    { label: 'Status', fieldName: 'Disruption_Status__c' },
    { label: 'Severity', fieldName: 'Severity__c' },
    {
        label: 'Disruption Date',
        fieldName: 'Disruption_Date__c',
        type: 'date'
    }
];

export default class TravelCareDisruptionList extends LightningElement {

    disruptions = [];
    columns = COLUMNS;
    error;
    isLoading = true;
    wiredDisruptionsResult;

    @wire(getRecentDisruptions)
    wiredDisruptions(result) {
        this.wiredDisruptionsResult = result;

        const { data, error } = result;

        if (data) {
            this.disruptions = data;
            this.error = undefined;
            this.isLoading = false;
        } else if (error) {
            this.error = error;
            this.disruptions = [];
            this.isLoading = false;

            this.showToast(
                'Error',
                'Unable to load disruption records.',
                'error'
            );

            console.error('Loading error:', error);
        }
    }

    get hasRecords() {
        return this.disruptions.length > 0;
    }

    get showEmptyMessage() {
        return !this.isLoading &&
            !this.error &&
            this.disruptions.length === 0;
    }

    async handleRefresh() {
        if (!this.wiredDisruptionsResult) {
            return;
        }

        this.isLoading = true;

        try {
            await refreshApex(this.wiredDisruptionsResult);

            this.showToast(
                'Success',
                'Disruptions refreshed successfully.',
                'success'
            );

        } catch (error) {
            this.error = error;

            this.showToast(
                'Error',
                'Unable to refresh disruptions.',
                'error'
            );

            console.error('Refresh error:', error);

        } finally {
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }
}