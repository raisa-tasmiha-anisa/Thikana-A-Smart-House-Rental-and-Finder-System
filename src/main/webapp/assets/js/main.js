/**
 * THIKANA - Vanilla JavaScript Core
 * Provides modal handling, mobile navigation, tab switching,
 * image gallery interaction, and UI confirmation dialogs.
 */

document.addEventListener('DOMContentLoaded', function () {
    // 1. Mobile Navigation Toggle
    const mobileToggle = document.querySelector('.mobile-toggle');
    const navLinks = document.querySelector('.nav-links');

    if (mobileToggle && navLinks) {
        mobileToggle.addEventListener('click', function () {
            const isHidden = window.getComputedStyle(navLinks).display === 'none';
            if (isHidden) {
                navLinks.style.display = 'flex';
                navLinks.style.flexDirection = 'column';
                navLinks.style.position = 'absolute';
                navLinks.style.top = '72px';
                navLinks.style.left = '0';
                navLinks.style.width = '100%';
                navLinks.style.backgroundColor = '#ffffff';
                navLinks.style.padding = '20px';
                navLinks.style.boxShadow = '0 10px 25px rgba(20,43,74,0.1)';
            } else {
                navLinks.style.display = '';
            }
        });
    }

    // 2. Modal Helper Functions
    window.openModal = function (modalId) {
        const modal = document.getElementById(modalId);
        if (modal) {
            modal.classList.add('active');
            document.body.style.overflow = 'hidden';
        }
    };

    window.closeModal = function (modalId) {
        const modal = document.getElementById(modalId);
        if (modal) {
            modal.classList.remove('active');
            document.body.style.overflow = '';
        }
    };

    // Close modal on click outside dialog
    document.querySelectorAll('.modal-overlay').forEach(function (overlay) {
        overlay.addEventListener('click', function (e) {
            if (e.target === overlay) {
                overlay.classList.remove('active');
                document.body.style.overflow = '';
            }
        });
    });

    // 3. Tab Switcher
    const tabBtns = document.querySelectorAll('[data-tab-target]');
    tabBtns.forEach(function (btn) {
        btn.addEventListener('click', function () {
            const targetId = btn.getAttribute('data-tab-target');
            const parent = btn.closest('.tabs-container') || document;

            // Remove active from sibling buttons
            btn.parentElement.querySelectorAll('[data-tab-target]').forEach(function (b) {
                b.classList.remove('active');
            });
            btn.classList.add('active');

            // Hide all tab panes in this container
            parent.querySelectorAll('.tab-pane').forEach(function (pane) {
                pane.style.display = 'none';
                pane.classList.remove('active');
            });

            // Show target pane
            const targetPane = document.getElementById(targetId);
            if (targetPane) {
                targetPane.style.display = 'block';
                targetPane.classList.add('active');
            }
        });
    });

    // 4. Property Details Image Gallery Switcher
    const mainImg = document.getElementById('mainPropertyImage');
    const thumbnails = document.querySelectorAll('.gallery-thumb');

    if (mainImg && thumbnails.length > 0) {
        thumbnails.forEach(function (thumb) {
            thumb.addEventListener('click', function () {
                const newSrc = thumb.getAttribute('data-full-src');
                if (newSrc) {
                    mainImg.src = newSrc;
                    thumbnails.forEach(t => t.classList.remove('active'));
                    thumb.classList.add('active');
                }
            });
        });
    }

    // 5. Confirmation Dialogs
    window.confirmAction = function (message) {
        return window.confirm(message || 'Are you sure you want to proceed?');
    };

    // 6. Smooth scroll for anchor links
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
        anchor.addEventListener('click', function (e) {
            const targetId = this.getAttribute('href');
            if (targetId && targetId !== '#') {
                const targetElement = document.querySelector(targetId);
                if (targetElement) {
                    e.preventDefault();
                    targetElement.scrollIntoView({ behavior: 'smooth' });
                }
            }
        });
    });

    // 7. Auto fade-out alerts after 6 seconds
    setTimeout(function () {
        document.querySelectorAll('.alert-auto-dismiss').forEach(function (alert) {
            alert.style.transition = 'opacity 0.5s ease';
            alert.style.opacity = '0';
            setTimeout(() => alert.remove(), 500);
        });
    }, 6000);
});
