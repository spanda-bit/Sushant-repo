import { LightningElement, api, track } from 'lwc';

export default class FloatingWarning extends LightningElement {
    @track isVisible = false;
    @track title = 'Information'; // Default title
    @track richTextMessage = '';  // Property to hold the HTML string

    // hide method is unchanged
    @api
    hide() {
        this.isVisible = false;
    }

    @api
    show(newTitle, htmlMsg) {
        this.title = newTitle || 'Information';
        this.richTextMessage = htmlMsg || '<p>No message provided.</p>';
        this.isVisible = true;
    }
}