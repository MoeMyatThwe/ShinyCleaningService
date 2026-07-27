/*
JAD-CA1
Class-DIT/FT/2A/23
Student Name: Moe Myat Thwe
Admin No.: P2340362
*/

document.addEventListener("DOMContentLoaded", function () {

    const toggleButtons =
        document.querySelectorAll(
            ".password-toggle-button"
        );

    toggleButtons.forEach(function (button) {

        button.addEventListener(
            "click",
            function () {

                const targetInputId =
                    button.getAttribute(
                        "data-password-target"
                    );

                const passwordInput =
                    document.getElementById(
                        targetInputId
                    );

                const icon =
                    button.querySelector("i");

                if (!passwordInput || !icon) {
                    return;
                }

                const passwordIsHidden =
                    passwordInput.type === "password";

                passwordInput.type =
                    passwordIsHidden
                        ? "text"
                        : "password";

                button.setAttribute(
                    "aria-pressed",
                    String(passwordIsHidden)
                );

                button.setAttribute(
                    "aria-label",
                    passwordIsHidden
                        ? "Hide password"
                        : "Show password"
                );

                icon.classList.toggle(
                    "fa-eye",
                    passwordIsHidden
                );

                icon.classList.toggle(
                    "fa-eye-slash",
                    !passwordIsHidden
                );

                passwordInput.focus();
            }
        );
    });
});