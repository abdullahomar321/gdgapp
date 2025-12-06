import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageTeamsScreen extends StatefulWidget {
  const ManageTeamsScreen({super.key});

  @override
  State<ManageTeamsScreen> createState() => _ManageTeamsScreenState();
}

class _ManageTeamsScreenState extends State<ManageTeamsScreen> {
  final _formAddMemberKey = GlobalKey<FormState>();
  final _formRemoveMemberKey = GlobalKey<FormState>();
  final _formDeleteTeamKey = GlobalKey<FormState>();

  // Controllers for Add Member
  final TextEditingController _teamIDController = TextEditingController();
  final TextEditingController _leadIDController = TextEditingController();
  final TextEditingController _teamNameController = TextEditingController();
  final TextEditingController _memberEmailController = TextEditingController();

  // Controllers for Remove Member
  final TextEditingController _removeTeamIDController = TextEditingController();
  final TextEditingController _removeMemberEmailController = TextEditingController();

  // Controller for Delete Team
  final TextEditingController _deleteTeamIDController = TextEditingController();

  bool _loadingAddMember = false;
  bool _loadingRemoveMember = false;
  bool _loadingDeleteTeam = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Adds a member to a team document; creates team if it doesn't exist
  Future<void> _addMemberToTeam() async {
    if (!_formAddMemberKey.currentState!.validate()) return;

    final teamID = _teamIDController.text.trim();
    final leadID = _leadIDController.text.trim();
    final teamName = _teamNameController.text.trim();
    final memberEmail = _memberEmailController.text.trim();

    setState(() => _loadingAddMember = true);

    try {
      final teamDocRef = _firestore.collection('teams').doc(teamID);
      final teamDoc = await teamDocRef.get();

      if (teamDoc.exists) {
        // Update members array
        await teamDocRef.update({
          'members': FieldValue.arrayUnion([memberEmail]),
        });
        // Optionally update leadID and team name if provided
        if (leadID.isNotEmpty) await teamDocRef.update({'leadID': leadID});
        if (teamName.isNotEmpty) await teamDocRef.update({'name': teamName});
      } else {
        // Create new team document
        await teamDocRef.set({
          'leadID': leadID,
          'name': teamName,
          'members': [memberEmail],
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member added to team successfully!')),
      );

      _memberEmailController.clear();
      _teamIDController.clear();
      _leadIDController.clear();
      _teamNameController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding member: $e')),
      );
    } finally {
      setState(() => _loadingAddMember = false);
    }
  }

  // Remove member email from members array only
  Future<void> _removeMemberFromTeam() async {
    if (!_formRemoveMemberKey.currentState!.validate()) return;

    final teamID = _removeTeamIDController.text.trim();
    final memberEmail = _removeMemberEmailController.text.trim();

    setState(() => _loadingRemoveMember = true);

    try {
      final teamDocRef = _firestore.collection('teams').doc(teamID);
      final teamDoc = await teamDocRef.get();

      if (!teamDoc.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Team does not exist')),
        );
      } else {
        await teamDocRef.update({
          'members': FieldValue.arrayRemove([memberEmail]),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Member removed from team')),
        );

        _removeTeamIDController.clear();
        _removeMemberEmailController.clear();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error removing member: $e')),
      );
    } finally {
      setState(() => _loadingRemoveMember = false);
    }
  }

  // Delete entire team document
  Future<void> _deleteTeam() async {
    if (!_formDeleteTeamKey.currentState!.validate()) return;

    final teamID = _deleteTeamIDController.text.trim();

    setState(() => _loadingDeleteTeam = true);

    try {
      final teamDocRef = _firestore.collection('teams').doc(teamID);
      final teamDoc = await teamDocRef.get();

      if (!teamDoc.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Team does not exist')),
        );
      } else {
        await teamDocRef.delete();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Team deleted successfully')),
        );

        _deleteTeamIDController.clear();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting team: $e')),
      );
    } finally {
      setState(() => _loadingDeleteTeam = false);
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool optional = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(
          fontSize: 18, fontFamily: 'Jost', fontWeight: FontWeight.w600, color: Colors.white),
      decoration: InputDecoration(
        labelText: label + (optional ? " (optional)" : ""),
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.pink.shade700, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.pink.shade900, width: 3),
        ),
        filled: true,
        fillColor: Colors.pink.shade400,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: optional
          ? null
          : validator ??
              (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter $label';
            }
            return null;
          },
    );
  }

  @override
  void dispose() {
    _teamIDController.dispose();
    _leadIDController.dispose();
    _teamNameController.dispose();
    _memberEmailController.dispose();

    _removeTeamIDController.dispose();
    _removeMemberEmailController.dispose();

    _deleteTeamIDController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade100,
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        title: const Text(
          'Manage Teams',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFamily: 'Jost',
            fontStyle: FontStyle.italic,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Add Member Section
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: Colors.pink.shade300,
                elevation: 8,
                shadowColor: Colors.pink.shade700.withOpacity(0.6),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formAddMemberKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Add Member to Team',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Jost',
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildTextField(label: 'Team ID', controller: _teamIDController),
                        const SizedBox(height: 16),
                        _buildTextField(
                          label: 'Team Lead Email',
                          controller: _leadIDController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Please enter lead email';
                            if (!RegExp(r'\S+@\S+\.\S+').hasMatch(val.trim())) return 'Enter valid email';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(label: 'Team Name', controller: _teamNameController, optional: true),
                        const SizedBox(height: 16),
                        _buildTextField(
                          label: 'Member Email',
                          controller: _memberEmailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Please enter member email';
                            if (!RegExp(r'\S+@\S+\.\S+').hasMatch(val.trim())) return 'Enter valid email';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _loadingAddMember ? null : _addMemberToTeam,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pink.shade700,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              elevation: 6,
                            ),
                            child: _loadingAddMember
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                              'Add Member',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Jost'),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Remove Member Section
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: Colors.pink.shade300,
                elevation: 8,
                shadowColor: Colors.pink.shade700.withOpacity(0.6),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formRemoveMemberKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Remove Member from Team',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Jost',
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildTextField(label: 'Team ID', controller: _removeTeamIDController),
                        const SizedBox(height: 16),
                        _buildTextField(
                          label: 'Member Email',
                          controller: _removeMemberEmailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Please enter member email';
                            if (!RegExp(r'\S+@\S+\.\S+').hasMatch(val.trim())) return 'Enter valid email';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _loadingRemoveMember ? null : _removeMemberFromTeam,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pink.shade700,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              elevation: 6,
                            ),
                            child: _loadingRemoveMember
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                              'Remove Member',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Jost'),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Delete Team Section
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: Colors.pink.shade300,
                elevation: 8,
                shadowColor: Colors.pink.shade700.withOpacity(0.6),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formDeleteTeamKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Delete Entire Team',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Jost',
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildTextField(label: 'Team ID', controller: _deleteTeamIDController),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _loadingDeleteTeam ? null : _deleteTeam,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pink.shade700,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              elevation: 6,
                            ),
                            child: _loadingDeleteTeam
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                              'Delete Team',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Jost'),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
