/*
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Moe Myat Thwe
    Admin No.: P2340362
*/

let adminModalTargetForm = null;
let adminModalPreviouslyFocusedElement = null;

document.addEventListener(
    "DOMContentLoaded",
    function () {

        const overlay =
            document.getElementById(
                "adminModalOverlay"
            );

        const cancelButton =
            document.getElementById(
                "adminModalCancelButton"
            );

        const confirmButton =
            document.getElementById(
                "adminModalConfirmButton"
            );

        if (
            !overlay
            || !cancelButton
            || !confirmButton
        ) {
            console.error(
                "The reusable admin modal elements could not be found."
            );

            return;
        }

        cancelButton.addEventListener(
            "click",
            closeAdminModal
        );

        confirmButton.addEventListener(
            "click",
            confirmAdminModal
        );

        overlay.addEventListener(
            "click",
            function (event) {

                /*
                 * Close only when the user clicks
                 * the dark area outside the modal.
                 */
                if (event.target === overlay) {
                    closeAdminModal();
                }
            }
        );

        document.addEventListener(
            "keydown",
            function (event) {

                if (
                    event.key === "Escape"
                    && overlay.classList.contains("show")
                ) {
                    closeAdminModal();
                }
            }
        );
    }
);

function openAdminModal(
    formId,
    title,
    message
) {
    const overlay =
        document.getElementById(
            "adminModalOverlay"
        );

    const titleElement =
        document.getElementById(
            "adminModalTitle"
        );

    const messageElement =
        document.getElementById(
            "adminModalMessage"
        );

    const cancelButton =
        document.getElementById(
            "adminModalCancelButton"
        );

    const targetForm =
        document.getElementById(formId);

    if (
        !overlay
        || !titleElement
        || !messageElement
        || !targetForm
    ) {
        console.error(
            "Unable to open the admin modal."
        );

        return;
    }

    adminModalTargetForm =
        targetForm;

    adminModalPreviouslyFocusedElement =
        document.activeElement;

    titleElement.textContent =
        title;

    messageElement.textContent =
        message;

    overlay.classList.add("show");

    overlay.setAttribute(
        "aria-hidden",
        "false"
    );

    document.body.classList.add(
        "admin-modal-open"
    );

    /*
     * Put keyboard focus inside the modal.
     */
    if (cancelButton) {
        cancelButton.focus();
    }
}

function closeAdminModal() {
    const overlay =
        document.getElementById(
            "adminModalOverlay"
        );

    if (!overlay) {
        return;
    }

    overlay.classList.remove("show");

    overlay.setAttribute(
        "aria-hidden",
        "true"
    );

    document.body.classList.remove(
        "admin-modal-open"
    );

    adminModalTargetForm = null;

    if (
        adminModalPreviouslyFocusedElement
        && typeof adminModalPreviouslyFocusedElement.focus
            === "function"
    ) {
        adminModalPreviouslyFocusedElement.focus();
    }

    adminModalPreviouslyFocusedElement =
        null;
}

function confirmAdminModal() {
    if (!adminModalTargetForm) {
        closeAdminModal();
        return;
    }

    const formToSubmit =
        adminModalTargetForm;

    /*
     * Close the modal before submitting.
     */
    closeAdminModal();

    /*
     * requestSubmit() behaves like a real form submission.
     * Fall back to submit() for older browsers.
     */
    if (
        typeof formToSubmit.requestSubmit
            === "function"
    ) {
        formToSubmit.requestSubmit();

    } else {
        formToSubmit.submit();
    }
}