AI_Lab Notebook for Tutorly

# Dheer:
Task 1.1 - AI generated user stories as required by the assignment brief. This was inputed into ChatGPT 5.0 with the prompt "Read through the uploaded assignment brief and create 9 user stories according to the project scenario"

The output was as follows - 


Requirement number - Requirement Type - Theme- Requirement 

1 - Functional - User Registration - As a student, I want to register an account using my email address and password so that I can securely access my personalised study planner. 

2 - Functional - User Login - As a registered student, I want to log in using my credentials so that I can access my saved tasks, deadlines, and study goals across sessions. 

3 - Functional - Task Creation - As a student, I want to create study tasks with a title, description, and deadline so that I can organise my academic responsibilities in one place. 

4 - Functional - Deadline Tracking - As a student, I want to view my upcoming tasks in chronological order of their deadlines so that I can prioritise assignments and manage my study time effectively. 

5 - Functional - Task Completion and Progress - As a student, I want to mark my study tasks as completed so that I can monitor my academic progress and distinguish completed work from outstanding tasks. 

6 - Functional - Study Goal Setting - As a student, I want to set measurable study goals with target dates so that I can establish clear academic objectives and work towards achieving them. 

7 - Functional - Mobile Deadline Notifications - As a student, I want to receive notifications on my mobile device before upcoming task deadlines so that I can complete my assignments on time and avoid missing important submissions. 

8 - Functional - Admin Dashboard - As an admin, I want to view registered student accounts and their overall task-completion statistics so that I can monitor application usage and student engagement. 

9 - Non-Functional - Application Performance - As a student, I want my study planner dashboard to load quickly on a mid-range Android device under normal network conditions so that I can access my academic schedule without unnecessary delays.

# Tom
Task 1.1 - ChatGPT 5.0 was also used to evaluate our improved version of the user stories and give us feedback in terms of feasbility and how measurable they are with the prompt "The original user stories have been updated to the following, do these requirements meet the project scenario in the brief and can they be reasonably tested"

Output - Yes, your improvised requirements still sufficiently address all the requirements outlined by the project scneario and accurately differentiate between the two types of users. The non-functional requirement is especially helpful when testing as the metrics are objective and tangible.

# Tom
Task 2: Chatgpt 5.0 was used to identify a streamlined way to keep a consistent colour scheme throughout the application using the prompt "Does Flutter have pre-existing colour libraries to use for an application?"

Output - Yes! Flutter has several built-in colour options, so you don't need to create your own colour library from scratch.

Beyond the hundreds of pre-defined colour schemes, you can create a custom colour palette so it is reuasble throughout the application. 

# Dheer:
Task 2: ChatGPT 5.0 was used to identify any available support with coding a calendar using the prompt "Are there any resources that can help code a calendar in flutter" 

Output - Absolutely. Flutter has some excellent calendar packages, tutorials, and code examples that can save you a lot of development time. I'd recommend looking at TableCalendar. Package: TableCalendar on pub.dev

# Tom
Task 2: ChatGPT 5.0 was used to familiarise ourselves with Firebase using the prompt "Can you write to firebase in runtime" 

Yes! You can write data to Firebase at runtime directly from a Flutter application. The most common approach is to use Cloud Firestore, which allows your application to create, update and delete records while it's running.

# Dheer and Tom:
Task 2: AI based code review. As required by the brief, a meaningful selection of our code was selected and asked AI to review it for quality issues. The meaninful sections of code that were selected were the calendar.dart, task_details.dart and tasks_screen.dart files. This is because they most directly contribute to the goals of the project that state it is designed to help manage deadlines and achieve study goals. 

The prompt was inputted into ChatGPT 5.0 as follows "read through the assignment brief attached as a pdf and understand the instructions and requirements of task 2.2. For the first bullet point, the 3 other files attached are the meaningful code we have selected. Review it for quality issues in alignment with the details added in the question (the stuff in brackets) and anything else you deem appropriate for us to review and add to our notebook" 

Output - The three files provide a reasonable basis for a meaningful code review because they cover different parts of your task-management functionality

Together, they provide a useful cross-section of your application's UI and interaction layer.

My initial assessment is that the code is relatively readable and uses Flutter conventions such as widgets, Provider, const constructors in several places, and separate components.

The 5 strongest parts of the code are:
1. Separation of concerns and modular architecture
2. Component reusability
3. Appropriate state management
4. Effective use of Dart's null safety and type safety
5. Encapsulation and decomposition of complex functionality

Some areas for concern worth addressing before your final submission are-
1. Constructor naming and potential compilation issue - your current code contains 
class tasks extends StatefulWidget {
  const new({super.key});

The constructor should be named after the class. As written, this is not a valid constructor declaration for tasks and is likely to prevent compilation.

2. Potentially Missing Error Handling - The document-opening operation is:
onTap: () => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => PdfScreen(assetPath: path),
  ),
),

If a document cannot be loaded, the application should ideally provide meaningful feedback instead of potentially displaying an error screen.

3. Accessibility - 
Your calendar uses different colours and shapes to differentiate admin and personal tasks.

This is a good design decision because the distinction is not exclusively colour-based.

However, consider whether the calendar indicators and other interactive elements have sufficient accessibility support, including appropriate contrast, semantics and touch-target sizes.

Upon reviewal of the feedback provided, we decided to accept the second piece of feedback around accessability, and recognized while there are no functional barriers in our code to a missing document or incorrect document uploaded, there is some room for improvement with the user's interpretation of what they did wrong. We hence added a message stating "Sorry this document could not be opened, it may be missing or may not be a valid PDF". This leaves little to no room for misinterpretation. 

We did however decide to reject the other two pieces of feedback provided. For the constructor naming feedback, the potential compilation error it identified is not something that reflected when we tried running our app. Hence we came to the conclusions since it didn't have access to all the code and just a specific section it was missing some key pieces of information. As for the accessability, we don't agree with the comment made about lack of interactive elements and contrast as we both feel the colour scheme is well designed and consistent accross pages with information clearly visible and organized. The calendar also does have interactive elements in the form of tasks that you can click on to "read more" about and are dinstinctly represented through different shapes. 


Task 2 - Unit Tests: As required by the brief, we asked ChatGPT 5.0 to write 8 unit tests for our application. We asked for 8 since the brief said at least 6, and since we had to evaluate the tests we expected the need to eliminate some of the ones initially suggested.

The prompt inputted was, "As asked for by the brief uploaded, generate 8 tests for our Tutorly application following the Arrange-Act-Assert pattern and are descriptively named"

Output - 
UT-01	Login button is displayed
UT-02	Tasks button navigates to the Tasks page
UT-03	Future task is classified as Due
UT-04	Past task is classified as Overdue
UT-05	Submitted task takes priority over overdue status
UT-06	Tasks are sorted chronologically by deadline
UT-07	Firebase JSON is correctly converted into a Task
UT-08	Gradebook correctly counts submissions awaiting marking

As expected, we chose to eliminate two of the tests generated, specifically the first and second one, as we interpreted both as widget tests as opposed to unit tests as stated by the brief. We also didn't think they addressed any of the core functionality of the app that may be relevant to users and simply tested the existence of a button as opposed to it's functionality and the other a meaningless navigation.

Additionally, we identified there were a lot more tests within helpers_test that were assessing the same task categorisation method. Hence we asked for a different test to be generated, which now assessess whether personal task data is converted into JSON before being stored in the Firebase.

Given the target outcomes for the app are to help students achieve goals and track deadlines I thought this set of tests assessed features and functionality of the app that were closely aligned with that and diverse as opposed to concentrated on one aspect of the code.



Here is a list of the final tests after evaluation and a screenshot of all tests passing when ran-

UT-03	Past task is classified as Overdue
UT-04	Submitted task takes priority over overdue status
UT-05	Tasks are sorted chronologically by deadline
UT-06	Firebase JSON is correctly converted into a Task
UT-07	Gradebook correctly counts submissions awaiting marking
UT-08 Personal task is correctly converted into JSON for storage


### Evidence of Successful Unit Tests

![Unit test results](screenshots/unit_tests.png)
