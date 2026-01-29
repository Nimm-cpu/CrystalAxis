$(document).ready(function() {
    const API_URL = 'http://localhost:5000/api';
    
    $('#bookingForm').on('submit', async function(e) {
        e.preventDefault();
        
        // Basic validation
        let isValid = true;
        $('input[required], select[required], textarea[required]').each(function() {
            if ($(this).val().trim() === '') {
                isValid = false;
                $(this).css('border-color', '#ff3333');
            } else {
                $(this).css('border-color', '#333');
            }
        });
        
        if (!isValid) {
            $('#bookingError').fadeIn().delay(3000).fadeOut();
            return;
        }
        
        // Collect form data
        const formData = {
            name: $('#name').val(),
            email: $('#email').val(),
            phone: $('#phone').val(),
            event_type: $('#event-type').val(),
            event_date: $('#event-date').val(),
            venue: $('#venue').val(),
            details: $('#details').val()
        };
        
        // Show loading state
        const submitBtn = $(this).find('button[type="submit"]');
        const originalText = submitBtn.html();
        submitBtn.html('<i class="fas fa-spinner fa-spin"></i> Processing...');
        submitBtn.prop('disabled', true);
        
        try {
            const response = await fetch(`${API_URL}/bookings`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify(formData)
            });
            
            const result = await response.json();
            
            if (result.success) {
                $('#bookingSuccess').html(`
                    <i class="fas fa-check-circle"></i> 
                    Booking #${result.booking_id} submitted successfully! 
                    We'll contact you within 24 hours.
                `).fadeIn();
                
                // Reset form
                $('#bookingForm')[0].reset();
                
                // Hide success message after 5 seconds
                setTimeout(() => {
                    $('#bookingSuccess').fadeOut();
                }, 5000);
                
            } else {
                $('#bookingError').text(result.error || 'Something went wrong').fadeIn();
            }
            
        } catch (error) {
            console.error('Error:', error);
            $('#bookingError').text('Connection error. Please try emailing us directly.').fadeIn();
            
        } finally {
            // Reset button state
            submitBtn.html(originalText);
            submitBtn.prop('disabled', false);
        }
    });
});