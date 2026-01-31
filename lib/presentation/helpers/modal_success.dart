part of 'helpers.dart';

void modalSuccess(BuildContext context, String text,
    {required VoidCallback onPressed}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.3), // Softer barrier color
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.transparent, // Transparent background
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0), // Modern rounded corners
        ),
        content: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1), // Soft shadow
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20.0),
          height: MediaQuery.of(context).size.height * 0.3,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_outline, // Modern outline icon
                color: Colors.greenAccent[400], // Soft green color for success
                size: 60,
              ),
              SizedBox(height: 20.0),
              TextFitsole(
                text: "Success",
                fontSize: 18,
                fontWeight: FontWeight.w600, // Slightly bolder for emphasis
                color: Colors.black87, // Softer color than pure black
              ),
              SizedBox(height: 10.0),
              TextFitsole(
                text: text,
                fontSize: 15,
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                color: Colors.grey[700]!, // Neutral text color
              ),
              SizedBox(height: 25.0), // Added spacing before the button
              ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent, // Flat design button
                  shadowColor: Colors.transparent, // No shadow
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    side: BorderSide(color: Colors.grey[300]!), // Border color
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                ),
                child: Text(
                  'Proceed',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87, // Consistent text color with modal
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
