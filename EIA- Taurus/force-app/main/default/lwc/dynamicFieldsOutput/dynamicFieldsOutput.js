import { LightningElement, track, wire } from 'lwc';
// Ensure EmployerBurdenController includes both methods
import getFieldsForCountry from '@salesforce/apex/EmployerBurdenController.getFieldsForCountry';
import getPicklistDetails from '@salesforce/apex/EmployerBurdenController.getPicklistDetails';

export default class DynamicFieldsOutput extends LightningElement {
    @track fieldsToDisplay = []; // Holds data for each dynamic combobox
    @track error;

    // Initial country, can be made dynamic later if needed
    countryName = 'Germany'; 
    // This should be the object API name that hosts the dynamic picklist fields
    objectApiName = 'Employer_Burden_Calculation__c'; 

get isDisabled() {
    return !this.field.options || this.field.options.length === 0;
}

    // 1. Wire to get the list of field API names for the country
    @wire(getFieldsForCountry, { countryName: '$countryName' })
    wiredCountryFields({ error, data }) {
        if (data) {
            this.error = undefined;
            if (data.length > 0) {
                this.loadPicklistDataForFields(data); // data is List<String> of field API names
            } else {
                this.fieldsToDisplay = []; // No fields configured for this country
            }
        } else if (error) {
            this.error = error;
            console.error('Error fetching fields for country:', JSON.stringify(error));
            this.fieldsToDisplay = [];
        }
    }

    // 2. Imperatively fetch picklist details for each field
    async loadPicklistDataForFields(fieldApiNames) {
        try {
            const fieldDataPromises = fieldApiNames.map(async (fieldApiName) => {
                if (!fieldApiName || fieldApiName.trim() === '') {
                    console.warn('Received an empty or null field API name. Skipping.');
                    return null; // Skip empty field names
                }
                try {
                    const picklistData = await getPicklistDetails({
                        objectApiName: this.objectApiName,
                        fieldApiName: fieldApiName.trim() // Ensure no leading/trailing spaces
                    });
                    return {
                        key: fieldApiName.trim(), // For LWC loop
                        fieldApiName: fieldApiName.trim(),
                        label: picklistData.fieldLabel || fieldApiName.trim(), // Fallback to API name if label is missing
                        options: picklistData.values.map(val => ({ label: val, value: val })),
                        value: '' // Initial selected value
                    };
                } catch (e) {
                    console.error(`Error fetching picklist for ${fieldApiName.trim()}:`, JSON.stringify(e));
                    return { // Provide a graceful fallback for individual field errors
                        key: fieldApiName.trim(),
                        fieldApiName: fieldApiName.trim(),
                        label: `Error loading options for ${fieldApiName.trim()}`,
                        options: [],
                        value: ''
                    };
                }
            });

            const resolvedFieldData = await Promise.all(fieldDataPromises);
            this.fieldsToDisplay = resolvedFieldData.filter(field => field !== null); // Filter out skipped fields
        } catch (e) {
            this.error = e;
            console.error('Error processing picklist data for fields:', JSON.stringify(e));
            this.fieldsToDisplay = []; // Clear display on major error
        }
    }

    // 3. Handle change for any combobox
    handleChange(event) {
        const fieldApiName = event.target.dataset.id; // Or event.target.name
        const selectedValue = event.detail.value;

        this.fieldsToDisplay = this.fieldsToDisplay.map(field => {
            if (field.fieldApiName === fieldApiName) {
                return { ...field, value: selectedValue };
            }
            return field;
        });
    }
}