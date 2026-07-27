<%-- 
    JAD-CA1
    Class-DIT/FT/2A/23
    Student Name: Moe Myat Thwe
    Admin No.: P2340362
--%>

<div id="deleteModal" class="modal-overlay">

    <div class="modal-box">

        <div class="modal-header">
            <h2 id="modalTitle">Delete Item</h2>
        </div>

        <div class="modal-body">
            <p id="modalMessage">
                Are you sure you want to delete this item?
            </p>
        </div>

        <div class="modal-footer">

            <button
                type="button"
                class="btn-cancel"
                onclick="closeDeleteModal()">

                Cancel

            </button>

            <button
                type="button"
                class="btn-delete"
                onclick="confirmDelete()">

                Delete

            </button>

        </div>

    </div>

</div>