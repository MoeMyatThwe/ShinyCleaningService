/*
JAD-CA1
Class-DIT/FT/2A/23
Student Name: Thiri Lae Win, Moe Myat Thwe
Admin No.: P2340739, P2340362
*/

function closeAuthModal(modalId) {
    const modalOverlay =
        document.getElementById(modalId);

    if (!modalOverlay) {
        return;
    }

    modalOverlay.classList.add("is-hidden");
}

document.addEventListener(
    "DOMContentLoaded",
    function () {

        document
            .querySelectorAll("[data-close-auth-modal]")
            .forEach(function (button) {

                button.addEventListener(
                    "click",
                    function () {

                        const modalId =
                            button.getAttribute(
                                "data-close-auth-modal"
                            );

                        closeAuthModal(modalId);
                    }
                );
            });

        document
            .querySelectorAll(".auth-modal-overlay")
            .forEach(function (overlay) {

                overlay.addEventListener(
                    "click",
                    function (event) {

                        if (event.target === overlay) {
                            overlay.classList.add(
                                "is-hidden"
                            );
                        }
                    }
                );
            });

        document.addEventListener(
            "keydown",
            function (event) {

                if (event.key !== "Escape") {
                    return;
                }

                document
                    .querySelectorAll(
                        ".auth-modal-overlay:not(.is-hidden)"
                    )
                    .forEach(function (overlay) {

                        overlay.classList.add(
                            "is-hidden"
                        );
                    });
            }
        );
    }
);