import { LightningElement, api,track } from 'lwc';
import TierPricingResetWarning from '@salesforce/label/c.TierPricingResetWarning'
import TierPricingDeleteWarning from '@salesforce/label/c.TierPricingDeleteWarning';


export default class ResetWarningModal extends LightningElement {

    @track warningMessage = TierPricingResetWarning;
    @track isDeleteWarning = false;

    @api displayWarning = false;
    @api displayDeleteWarning

    @api continueHandler()
    {
        
        const evt = new CustomEvent('warning',{detail:this.isDeleteWarning})
        console.log('Continue Handle Event Data:' + '' + evt.detail);
        this.closeWarning();
        this.dispatchEvent(evt);

        
    }

    closeWarning()
    {
        this.displayWarning= false;
        this.isDeleteWarning = false;
    }

    openWarning()
    {   
        this.displayWarning = true;
    }

    @api openResetWarning()
    {
        this.warningMessage = TierPricingResetWarning;
        this.openWarning();
    }

    @api openDeleteWarning()
    {
        this.warningMessage = TierPricingDeleteWarning;
        this.isDeleteWarning = true;
        this.openWarning();
    }

    
    
}