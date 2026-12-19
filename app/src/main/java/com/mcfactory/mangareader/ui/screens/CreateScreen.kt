// SCREEN · Create
// Composes blocks: LargeTitle, Notice, ActionCard.
// The starting point to create a manga or pick one to edit.

package com.mcfactory.mangareader.ui.screens

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.blocks.ActionCard
import com.mcfactory.mangareader.ui.blocks.LargeTitle
import com.mcfactory.mangareader.ui.blocks.Notice

/** `notice` is a short message after saving, for example "«Name» created". */
@Composable
fun CreateScreen(notice: String?, onCreate: () -> Unit, onEdit: () -> Unit) {
    val s = LocalStyle.current
    Column(
        Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .safeDrawingPadding()
            .padding(start = s.s4, top = s.s4, end = s.s4, bottom = 100.dp),
    ) {
        LargeTitle("Create", subtitle = "First create the manga; chapters are added from inside each manga.")
        if (notice != null) Notice(notice, Modifier.padding(bottom = s.s4))
        ActionCard(R.drawable.ic_library_add, "Create manga", onCreate, subtitle = "Name and cover; add chapters afterwards")
        Spacer(Modifier.height(s.s3))
        ActionCard(R.drawable.ic_edit, "Edit manga", onEdit, subtitle = "Change name or cover")
    }
}
