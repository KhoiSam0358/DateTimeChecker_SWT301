package datetimechecker.desktop;

import java.awt.BasicStroke;
import java.awt.Color;
import java.awt.Dimension;
import java.awt.Font;
import java.awt.FontMetrics;
import java.awt.GradientPaint;
import java.awt.Graphics;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.event.WindowAdapter;
import java.awt.event.WindowEvent;
import javax.swing.BorderFactory;
import javax.swing.JButton;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JOptionPane;
import javax.swing.JPanel;
import javax.swing.JTextField;
import javax.swing.SwingConstants;
import javax.swing.SwingUtilities;
import javax.swing.UIManager;

public final class DateTimeCheckerApp {
    private DateTimeCheckerApp() {
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            setLookAndFeel();
            DateTimeCheckerFrame frame = new DateTimeCheckerFrame();
            frame.setVisible(true);
        });
    }

    private static void setLookAndFeel() {
        try {
            UIManager.setLookAndFeel(UIManager.getSystemLookAndFeelClassName());
        } catch (ReflectiveOperationException | javax.swing.UnsupportedLookAndFeelException exception) {
            // Keep the default Swing look and feel if Windows style is not available.
        }
    }
}

final class DateTimeCheckerFrame extends JFrame {
    private final JTextField dayTextField = new JTextField();
    private final JTextField monthTextField = new JTextField();
    private final JTextField yearTextField = new JTextField();
    private boolean exitConfirmed;

    DateTimeCheckerFrame() {
        super("Form1");

        setSize(458, 350);
        setLocationRelativeTo(null);
        setResizable(false);
        setDefaultCloseOperation(DO_NOTHING_ON_CLOSE);

        addWindowListener(new WindowAdapter() {
            @Override
            public void windowClosing(WindowEvent event) {
                confirmExit();
            }
        });

        JPanel content = new JPanel(null);
        content.setBackground(Color.WHITE);
        content.setBorder(BorderFactory.createLineBorder(Color.GRAY));
        setContentPane(content);

        FptLogoPanel logo = new FptLogoPanel();
        logo.setBounds(30, 7, 198, 62);
        content.add(logo);

        JLabel titleLabel = new JLabel("Date Time Checker", SwingConstants.CENTER);
        titleLabel.setForeground(new Color(0, 128, 255));
        titleLabel.setFont(new Font("Arial", Font.PLAIN, 40));
        titleLabel.setBounds(0, 84, 440, 48);
        content.add(titleLabel);

        addField(content, "Day", dayTextField, 116, 150);
        addField(content, "Month", monthTextField, 116, 180);
        addField(content, "Year", yearTextField, 116, 210);

        JButton clearButton = new JButton("Clear");
        clearButton.setFont(new Font("Arial", Font.BOLD, 12));
        clearButton.setBounds(106, 248, 82, 25);
        clearButton.addActionListener(event -> clearForm());
        content.add(clearButton);

        JButton checkButton = new JButton("Check");
        checkButton.setFont(new Font("Arial", Font.BOLD, 12));
        checkButton.setBounds(216, 248, 82, 25);
        checkButton.addActionListener(event -> checkDate());
        content.add(checkButton);

        getRootPane().setDefaultButton(checkButton);
    }

    private static void addField(JPanel content, String labelText, JTextField textField, int x, int y) {
        JLabel label = new JLabel(labelText);
        label.setFont(new Font("Arial", Font.BOLD, 12));
        label.setBounds(x, y, 50, 20);
        content.add(label);

        textField.setFont(new Font("Arial", Font.PLAIN, 12));
        textField.setBounds(x + 52, y - 4, 112, 23);
        content.add(textField);
    }

    private void confirmExit() {
        if (exitConfirmed) {
            dispose();
            return;
        }

        int result = JOptionPane.showConfirmDialog(
                this,
                "Are you sure to exit?",
                "Confirm",
                JOptionPane.YES_NO_OPTION,
                JOptionPane.INFORMATION_MESSAGE);

        if (result == JOptionPane.YES_OPTION) {
            exitConfirmed = true;
            dispose();
        }
    }

    private void checkDate() {
        FieldValidationResult dayResult = validateAndShowError("Day", dayTextField.getText(), 1, 31);
        if (dayResult.status() != FieldValidationStatus.VALID) {
            dayTextField.requestFocusInWindow();
            return;
        }

        FieldValidationResult monthResult = validateAndShowError("Month", monthTextField.getText(), 1, 12);
        if (monthResult.status() != FieldValidationStatus.VALID) {
            monthTextField.requestFocusInWindow();
            return;
        }

        FieldValidationResult yearResult = validateAndShowError("Year", yearTextField.getText(), 1, Short.MAX_VALUE);
        if (yearResult.status() != FieldValidationStatus.VALID) {
            yearTextField.requestFocusInWindow();
            return;
        }

        byte day = (byte) dayResult.value();
        byte month = (byte) monthResult.value();
        short year = yearResult.value();
        boolean validDate = DateValidator.isValidDate(year, month, day);
        String formattedDate = String.format("%02d/%02d/%04d", day, month, year);
        String message = validDate
                ? formattedDate + " is correct date time!"
                : formattedDate + " is NOT correct date time!";

        JOptionPane.showMessageDialog(
                this,
                message,
                "Message",
                JOptionPane.INFORMATION_MESSAGE);
    }

    private FieldValidationResult validateAndShowError(
            String fieldName,
            String value,
            int minimum,
            int maximum) {
        FieldValidationResult result = DateValidator.validateField(fieldName, value, minimum, maximum);
        if (result.status() == FieldValidationStatus.VALID) {
            return result;
        }

        JOptionPane.showMessageDialog(
                this,
                result.message(),
                "Error",
                JOptionPane.ERROR_MESSAGE);
        return result;
    }

    private void clearForm() {
        dayTextField.setText("");
        monthTextField.setText("");
        yearTextField.setText("");
        dayTextField.requestFocusInWindow();
    }
}

final class FptLogoPanel extends JPanel {
    FptLogoPanel() {
        setBackground(Color.WHITE);
        setPreferredSize(new Dimension(198, 62));
    }

    @Override
    protected void paintComponent(Graphics graphics) {
        super.paintComponent(graphics);

        Graphics2D g = (Graphics2D) graphics.create();
        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING, RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
        g.scale(getWidth() / 198.0, getHeight() / 62.0);

        drawParallelogram(g, new Color(18, 60, 170), 5, 35, 25, 0, 56, 0, 36, 35);
        drawParallelogram(g, new Color(243, 111, 33), 33, 35, 53, 0, 84, 0, 64, 35);
        drawParallelogram(g, new Color(44, 173, 77), 61, 35, 81, 0, 112, 0, 92, 35);

        g.setColor(Color.WHITE);
        g.setFont(new Font("Arial Black", Font.ITALIC, 24));
        g.drawString("F", 19, 30);
        g.drawString("P", 49, 30);
        g.drawString("T", 77, 30);

        g.setColor(new Color(35, 71, 168));
        g.setFont(new Font("Arial Black", Font.ITALIC, 17));
        g.drawString("UNIVERSITY", 100, 28);

        g.setFont(new Font("Arial", Font.BOLD, 12));
        drawSpacedString(g, "DREAM OF INNOVATION", 0, 54, 1);

        g.dispose();
    }

    private static void drawParallelogram(
            Graphics2D g,
            Color color,
            int x1,
            int y1,
            int x2,
            int y2,
            int x3,
            int y3,
            int x4,
            int y4) {
        g.setPaint(new GradientPaint(x2, y2, color.brighter(), x1, y1, color.darker()));
        g.fillPolygon(new int[] {x1, x2, x3, x4}, new int[] {y1, y2, y3, y4}, 4);
        g.setColor(Color.WHITE);
        g.setStroke(new BasicStroke(1F));
    }

    private static void drawSpacedString(Graphics2D g, String text, int x, int y, int spacing) {
        FontMetrics metrics = g.getFontMetrics();
        int currentX = x;
        for (char character : text.toCharArray()) {
            g.drawString(String.valueOf(character), currentX, y);
            currentX += metrics.charWidth(character) + spacing;
        }
    }
}
