// Put your app's own JavaScript here.

// Remove the waiter loading overlay after 3 seconds
jQuery(document).ready(function () {
    setTimeout(function () {
        $('.waiter-overlay').remove();
    }, 3000);
});
