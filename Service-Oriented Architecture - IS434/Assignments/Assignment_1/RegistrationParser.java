import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import org.w3c.dom.*;

public class RegistrationParser {
    static final String STUDENT_ID = "20231143";
    static final String STUDENT_NAME = "Mohammed Atef";
    static final String FILE_NAME = "registration_" + STUDENT_ID + ".xml";

    public static void main(String[] args) {

        try {
            Document doc = loadXML();

            printHeader(doc);
            printStudents(doc);
            searchStudent(doc, STUDENT_ID);

        } catch (Exception e) {
            System.out.println(e.getMessage());
        }
    }

    public static Document loadXML() throws Exception {

        DocumentBuilderFactory factory =
                DocumentBuilderFactory.newInstance();

        DocumentBuilder builder = factory.newDocumentBuilder();

        Document doc = builder.parse(FILE_NAME);
        doc.getDocumentElement().normalize();

        return doc;
    }

    public static void printHeader(Document doc) {

        System.out.println("Submitted by: " + STUDENT_NAME + " - " + STUDENT_ID);
        System.out.println("Root element: " +
                doc.getDocumentElement().getTagName());
    }

    public static void printStudents(Document doc) {

        NodeList students = doc.getElementsByTagName("student");

        for (int i = 0; i < students.getLength(); i++) {

            Element student = (Element) students.item(i);

            String name = getStudentName(student);
            NodeList courses = student.getElementsByTagName("course");

            int totalCredits = 0;
            String inProgress = "";

            for (int j = 0; j < courses.getLength(); j++) {

                Element course = (Element) courses.item(j);

                totalCredits += getCredits(course);

                if (isInProgress(course)) {

                    if (!inProgress.isEmpty()) {
                        inProgress += ", ";
                    }

                    inProgress += getCourseTitle(course);
                }
            }

            System.out.println("Student: " + name
                    + " | courses: " + courses.getLength()
                    + " | total credits: " + totalCredits
                    + " | in progress: " + inProgress);
        }
    }

    public static String getStudentName(Element student) {

        return student.getElementsByTagName("name")
                .item(0).getTextContent();
    }

    public static String getCourseTitle(Element course) {

        return course.getElementsByTagName("title")
                .item(0).getTextContent();
    }

    public static int getCredits(Element course) {

        return Integer.parseInt(
                course.getElementsByTagName("credits")
                        .item(0).getTextContent());
    }

    public static boolean isInProgress(Element course) {

        return course.getElementsByTagName("grade").getLength() == 0;
    }

    public static void searchStudent(Document doc, String sid) {

        NodeList students = doc.getElementsByTagName("student");

        for (int i = 0; i < students.getLength(); i++) {

            Element student = (Element) students.item(i);

            if (student.getAttribute("sid").equals(sid)) {

                String name = getStudentName(student);
                String level = student.getAttribute("level");

                System.out.println("Found by sid = " + sid
                        + ": " + name + " (level: " + level + ")");

                return;
            }
        }

        System.out.println("Student not found: " + sid);
    }
}

// ----- ERROR ----- 

/*
[Fatal Error] registration_20231143.xml:10:11: The element type "title" must be terminated by the matching end-tag "</title>".
The element type "title" must be terminated by the matching end-tag "</title>".

Explanation: The XML file "registration_20231143.xml" has a syntax error on line 10, column 11. The opening tag <title> is not properly closed with a matching </title> end tag. 
This causes the XML parser to throw a fatal error, indicating that the document is not well-formed.
*/