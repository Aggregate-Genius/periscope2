/* periscope2 package JavaScript
 *
 * Loaded in every periscope2 app as an ES module, through the HTML dependency
 * from periscope2_dependency(). As a module it runs in strict mode, after the
 * page has been parsed, so after the app's own www/js/custom.js. It creates no
 * global variables, except initializeReactTableTooltips().
 */

// Control busy indicator div in the header
let busyTimeout;

setInterval(function() {
    if ($('html').attr('class')=='shiny-busy') {
        busyTimeout = setTimeout(function() {
            if ($('html').attr('class')=='shiny-busy') {
                $('div.periscope-busy-ind').css('display', 'inline-flex');
                $('div.periscope-busy-ind').fadeIn(500);
            }
        }, 250);
    } else {
        if (typeof busyTimeout !== 'undefined') {
            clearTimeout(busyTimeout);
        }

        $('div.periscope-busy-ind').hide();
    }
}, 100);


function initializeReactTableTooltips() {
    // Initialize all downloadable react table tooltips
    $('.periscope-downloadable-react-table-button span.btn-group')
        .tooltip()
        .attr('data-tooltip-for', 'react-download-button');

    // Add event handler only once
    $(document).off('show.bs.tooltip.custom').on('show.bs.tooltip.custom', function(e) {
        var $trigger = $(e.target);
        var tooltipFor = $trigger.attr('data-tooltip-for');

        if (tooltipFor) {
            var tooltipInstance = $trigger.data('bs.tooltip');
            var $tip = $(tooltipInstance.tip);
            $tip.attr('data-tooltip-for', tooltipFor);
        }
    });
}


// Apps may call this, so keep it global
window.initializeReactTableTooltips = initializeReactTableTooltips;

$(document).ready(function() {
    initializeReactTableTooltips();
});


// Resolve bs4Dash alert title and close button issues
Shiny.addCustomMessageHandler('pcreate-alert', function (message) {
    // setup target
    var alertTarget;
    var id = '';

    if (message.id) {
        id          = message.id;
        alertTarget = `#${message.id}`;
    } else if (message.selector) {
        id          = message.selector.replace(/#|\./g, '');
        alertTarget = message.selector;
    }

    // build the tag from options
    var config = message.options, alertCl, alertTag, iconType, closeButton, titleTag, contentTag;

    alertCl = 'alert alert-dismissible';
    if (config.status !== undefined) {
        alertCl = `${alertCl} alert-${config.status}`;
    }

    if (config.elevation !== undefined) {
        alertCl = `${alertCl} elevation-${config.elevation}`;
    }

    switch (config.status) {
        case 'primary': iconType = 'info';
            break;
        case 'danger': iconType = 'ban';
            break;
        case 'info': iconType = 'info';
            break;
        case 'warning': iconType = 'warning';
            break;
        case 'success': iconType = 'check';
            break;
        default: console.warn(`${config.status} does not belong to allowed statuses!`)
    }

    closeButton = '';

    if (config.closable) {
        closeButton = '<button type="button" class="close" data-dismiss="alert" aria-hidden="true">x</button>'
    }

    const title = config.title;
    if (title) {
        titleTag = `<h5><i class="icon fa fa-${iconType}"></i>${title}</h5>`
        contentTag = config.content;

        alertTag = `<div
            id="${id}-alert"
            class="${alertCl}">
            ${closeButton}${titleTag}${contentTag}
            </div>`
    } else {
        contentTag = `<i class="icon fa fa-${iconType}"></i>${config.content}`

        alertTag = `<div
            id="${id}-alert"
            class="${alertCl}">
            ${closeButton}${contentTag}
            </div>`
    }


    if (config.width !== undefined) {
        alertTag = `<div class="col-sm-${config.width}">${alertTag}</div>`
    }

    // add it to the DOM if no existing alert is found in the anchor
    if ($(`#${message.id}-alert`).length === 0) {
        $(alertTarget).append(alertTag);
        Shiny.setInputValue(message.id, true, { priority: 'event' });

        // add events only after element is inserted

        // callback -> give ability to perform more actions on the Shiny side
        // once the alert is closed
        $(`#${message.id}-alert`).on('closed.bs.alert', function () {
            Shiny.setInputValue(message.id, false, { priority: 'event' });
        });
        // Clicking on close button does not trigger any event.
        // Trigger the closed.bs.alert event.
        $('[data-dismiss="alert"]').on('click', function () {
            var alertId = $(this).parent.attr('id');
            $(`#${alertId}.`).trigger('closed.bs.alert');
        });

    } else {
        console.warn(`${alertTarget} already has an alert!`);
    }
});
