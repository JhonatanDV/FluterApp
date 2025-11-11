import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:interview_ai/features/cv_upload/presentation/providers/cv_upload_provider.dart';
import 'package:interview_ai/features/interview/domain/entities/interview_entity.dart';
import 'package:interview_ai/features/interview/presentation/providers/interview_provider.dart';

class InterviewChatScreen extends ConsumerStatefulWidget {
  const InterviewChatScreen({super.key});

  @override
  ConsumerState<InterviewChatScreen> createState() => _InterviewChatScreenState();
}

class _InterviewChatScreenState extends ConsumerState<InterviewChatScreen> {
  final ChatUser _user = ChatUser(id: '1', firstName: 'You');
  final ChatUser _ai = ChatUser(id: '2', firstName: 'AI Interviewer');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startInterviewIfNeeded();
    });
  }

  void _startInterviewIfNeeded() {
    final interviewState = ref.read(interviewProvider);
    final cvState = ref.read(cvUploadProvider);

    if (interviewState.currentInterview == null && cvState.currentCV != null) {
      // Check if there's an existing interview for this CV that was completed
      final existingInterview = interviewState.interviewHistory
          .where((interview) =>
              interview.cvId == cvState.currentCV!.id &&
              interview.status == InterviewStatus.completed)
          .toList();

      if (existingInterview.isNotEmpty) {
        // If there's a completed interview, don't start a new one
        // Instead, navigate to evaluation or show a message
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.go('/evaluation');
        });
      } else {
        // Start a new interview
        ref.read(interviewProvider.notifier).startInterview(
              cvState.currentCV!.id,
              cvState.currentCV!.extractedText,
            );
      }
    }
  }

  void _onSend(ChatMessage message) {
    ref.read(interviewProvider.notifier).submitResponse(message.text);
  }

  void _submitMultipleChoiceAnswer(String answer) {
    ref.read(interviewProvider.notifier).submitResponse(answer);
  }

  @override
  Widget build(BuildContext context) {
    final interviewState = ref.watch(interviewProvider);
    final cvState = ref.watch(cvUploadProvider);

    if (cvState.currentCV == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Interview'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('No CV uploaded'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Upload CV'),
              ),
            ],
          ),
        ),
      );
    }

    if (interviewState.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Interview'),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Generating personalized interview questions...'),
            ],
          ),
        ),
      );
    }

    if (interviewState.currentInterview == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Interview'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (interviewState.error != null)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Error: ${interviewState.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    final interview = interviewState.currentInterview!;
    final messages = interview.messages.map((msg) {
      return ChatMessage(
        user: msg.isUser ? _user : _ai,
        createdAt: msg.timestamp,
        text: msg.text,
      );
    }).toList().reversed.toList();

    final isCompleted = interview.status == InterviewStatus.completed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interview in Progress'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            ref.read(interviewProvider.notifier).resetInterview();
            context.go('/');
          },
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.indigo],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
        'Question ${interviewState.currentQuestionIndex + 1}/${interview.questions.length} (${interview.questions[interviewState.currentQuestionIndex].type == QuestionType.multipleChoice ? 'Multiple Choice' : 'Text'})',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (cvState.currentCV != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.blue.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CV: ${cvState.currentCV!.fileName}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Skills: ${cvState.currentCV!.skills.join(", ")}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          if (isCompleted)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.green.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🎉 Interview Completed!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.go('/evaluation');
                          },
                          icon: const Icon(Icons.analytics),
                          label: const Text('View Evaluation'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.go('/');
                          },
                          icon: const Icon(Icons.home),
                          label: const Text('Go Home'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          // Progress Indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (interviewState.currentQuestionIndex + 1) / interview.questions.length,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${interviewState.currentQuestionIndex + 1} of ${interview.questions.length}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${((interviewState.currentQuestionIndex + 1) / interview.questions.length * 100).round()}% Complete',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (interview.questions.isNotEmpty && interviewState.currentQuestionIndex < interview.questions.length)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        interview.questions[interviewState.currentQuestionIndex].type == QuestionType.multipleChoice
                            ? Icons.quiz
                            : Icons.mic,
                        color: Theme.of(context).primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        interview.questions[interviewState.currentQuestionIndex].type == QuestionType.multipleChoice
                            ? 'Select your answer:'
                            : 'Speak or type your answer:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.blue,
                        ),
                      ),
                      const Spacer(),
                      if (interview.questions[interviewState.currentQuestionIndex].type != QuestionType.multipleChoice)
                        Row(
                          children: [
                            IconButton(
                              onPressed: interviewState.isSpeaking
                                  ? () => ref.read(interviewProvider.notifier).stopSpeaking()
                                  : () => ref.read(interviewProvider.notifier).speakCurrentQuestion(),
                              icon: Icon(
                                interviewState.isSpeaking ? Icons.stop : Icons.volume_up,
                                color: Theme.of(context).primaryColor,
                              ),
                              tooltip: interviewState.isSpeaking ? 'Stop speaking' : 'Read question aloud',
                            ),
                            IconButton(
                              onPressed: interviewState.isListening
                                  ? () => ref.read(interviewProvider.notifier).stopListening()
                                  : () => ref.read(interviewProvider.notifier).startVoiceInput(),
                              icon: Icon(
                                interviewState.isListening ? Icons.stop : Icons.mic,
                                color: interviewState.isListening ? Colors.red : Theme.of(context).primaryColor,
                              ),
                              tooltip: interviewState.isListening ? 'Stop listening' : 'Voice input',
                            ),
                          ],
                        ),
                    ],
                  ),
                  if (interview.questions[interviewState.currentQuestionIndex].type == QuestionType.multipleChoice) ...[
                    const SizedBox(height: 12),
                    ...interview.questions[interviewState.currentQuestionIndex].options!.map((option) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isCompleted ? null : () => _submitMultipleChoiceAnswer(option),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black87,
                          elevation: 2,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(color: Colors.blue, width: 1),
                          ),
                          textStyle: const TextStyle(fontSize: 16),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Flexible(
                            child: Text(option),
                          ),
                        ),
                      ),
                    )),
                  ],
                ],
              ),
            ),
          Expanded(
            child: DashChat(
              currentUser: _user,
              onSend: isCompleted ? (_) {} : _onSend,
              messages: messages,
              messageOptions: MessageOptions(
                currentUserContainerColor: Colors.blue.shade100,
                containerColor: Colors.grey.shade200,
                showTime: true,
                textColor: Colors.black,
              ),
              inputOptions: InputOptions(
                sendButtonBuilder: (onSend) {
                  return IconButton(
                    onPressed: (isCompleted || interviewState.isGeneratingFeedback) ? null : onSend,
                    icon: const Icon(Icons.send),
                    color: Colors.blue,
                  );
                },
              ),
            ),
          ),
          if (interviewState.isGeneratingFeedback)
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('AI is evaluating your response...'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
